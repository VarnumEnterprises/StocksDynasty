// Stocks Dynasty — the inner circle pages: the meeting
// surface and the counsel conversation (Decisions 84 to 90),
// built structure-first under the Away Ruling of December 8,
// 2026: the four unmocked surfaces build without mockups, are
// judged in play, and owe their fidelity to the 0.4.x pass.
// These pages are therefore plain, complete, and accessible in
// the house style — the office's plaques, the conversation's
// panels, the book's own words — and nothing more.
//
// The meeting surface states, from real state, who stands in
// the circle and who does not, and what introduction each
// unmet investor requires: the routes the research record
// gives him, each read against the morning's book, the
// morning's firm, and the morning's portfolio, so the words
// and the law never disagree (the same IntroductionStatus the
// reconciliation stamps from). The counsel conversation
// follows the assistant conversation's pattern (Decision 97):
// counsel is given in his voice from his line banks, the
// ticket it prepares is the player's to work, and the working
// — never the asking — is what moves money and marks the lot.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'circle_state.dart';
import 'client_state.dart';
import 'client_trading.dart';
import 'clients.dart';
import 'founding.dart' show formatCents, formatMonthYear;
import 'rivals_state.dart';
import 'saves.dart';
import 'trading.dart' show formatFullDate;
import 'tray.dart';
import 'tray_state.dart';
import 'variation.dart';

/// Brings one session's circle forward to the engine's
/// morning, in the tray helper's manner (lib/tray.dart): the
/// book and the tray reconcile first — the circle's
/// reconciliation reads the book as they leave it and lays its
/// memoranda in the settled tray — and the circle after them.
/// A companion that does not stand leaves the circle
/// unreconciled rather than inventing one; the founding gate
/// proved the files in this run, and a load that nevertheless
/// fails leaves the circle standing as it was. Where the
/// reconciliation moved anything, the session's own chain
/// writes it, unawaited, as the founding write is written.
Future<void> reconcileSessionCircle(FirmSession session) async {
  await reconcileSessionTray(session);
  final InnerCircleState? circle = session.circle;
  final ClientBookState? book = session.clientBook;
  final MessageTrayState? tray = session.messageTray;
  if (circle == null || book == null || tray == null) {
    return;
  }
  final CircleRoster circleRoster = await loadCircleRoster();
  final ClientRoster clientRoster = await loadClientRoster();
  final LineBanks banks = await loadLineBanks();
  final bool changed = reconcileInnerCircle(
    circle: circle,
    circleRoster: circleRoster,
    book: book,
    clientRoster: clientRoster,
    tray: tray,
    banks: banks,
    engine: session.engine,
    house: session.house,
    bankruptcy: session.bankruptcy,
    today: session.engine.clock.currentDate,
    rivals: session.rivals,
  );
  if (changed) {
    // The write rides the session's chain unawaited, as the
    // founding's own write does: the page never waits on a
    // disk for its morning.
    unawaited(session.saveNow());
  }
}

/// One panel in the conversation's dress: cream paper, a brass
/// frame, and room to breathe — the counsel conversation and
/// the meeting surface share the assistant's panels, as the
/// tray build set them.
Widget _circlePanel({required List<Widget> children}) {
  return Container(
    decoration: BoxDecoration(
      color: const Color(0xFFFBF5E3),
      border: Border.all(color: kBrassGold, width: 1.5),
      borderRadius: BorderRadius.circular(6),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
}

/// A panel heading in the house form: navy serif with header
/// semantics, Title Case as the headers of the house stand.
Widget _circlePanelHeading(String text) {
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

/// A body paragraph in the house serif.
Widget _circleText(String text, {double size = 16}) {
  return Text(
    text,
    style: brandSerif(fontSize: size, color: kInkBrown, height: 1.55),
  );
}

/// The meeting surface (Decisions 84 and 85): the circle as
/// it stands this morning — its members, the investors not yet
/// met with the introduction each one requires stated in
/// words, and the record of those who have left.
class InnerCirclePage extends StatefulWidget {
  const InnerCirclePage({super.key, required this.session});

  final FirmSession session;

  @override
  State<InnerCirclePage> createState() => _InnerCirclePageState();
}

class _InnerCirclePageState extends State<InnerCirclePage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => widget.session.engine;
  GameDate get _today => _engine.clock.currentDate;

  CircleRoster? _circleRoster;
  ClientRoster? _clientRoster;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _session.onSaveError = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    };
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      await reconcileSessionCircle(_session);
      _circleRoster = await loadCircleRoster();
      _clientRoster = await loadClientRoster();
    } catch (_) {
      // The founding gate proved the files in this run; a load
      // that nevertheless fails leaves the page at its reading
      // line rather than inventing a circle.
    }
    if (mounted) {
      setState(() {
        _ready = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'The Inner Circle',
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
              constraints: const BoxConstraints(maxWidth: 920),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: _body(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    final CircleRoster? circleRoster = _circleRoster;
    final ClientRoster? clientRoster = _clientRoster;
    final InnerCircleState? circle = _session.circle;
    final ClientBookState? book = _session.clientBook;
    if (!_ready ||
        circleRoster == null ||
        clientRoster == null ||
        circle == null ||
        book == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          'Reading the circle…',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown),
        ),
      );
    }
    final CircleFacts facts = circleFacts(
      engine: _engine,
      circle: circle,
      today: _today,
      bankruptcy: _session.bankruptcy,
    );
    final List<Widget> children = <Widget>[
      Text(
        'In-Game Date • ${formatMonthYear(_today)}',
        textAlign: TextAlign.center,
        style: brandSerif(
          fontSize: 14,
          color: kInkBrown.withValues(alpha: 0.8),
          letterSpacing: 2.5,
        ),
      ),
      const SizedBox(height: 16),
      Text(
        'Above the client book stands the inner circle: the '
        'famous money of the era, won by standing and by '
        'introduction on the terms each investor states, and '
        'held by regard. Counsel is a confidant gift, given in '
        'his own voice, and worth exactly what the record says '
        'it is worth.',
        textAlign: TextAlign.center,
        style: brandSerif(
          fontSize: 14.5,
          color: kInkBrown.withValues(alpha: 0.85),
          height: 1.45,
        ),
      ),
      const SizedBox(height: 18),
      AdvanceControl(
        session: _session,
        paperBackLabel: 'Back to the Inner Circle',
        onChanged: () {
          unawaited(_refresh());
        },
      ),
      const SizedBox(height: 28),
      _circlePanelHeading('Of the Circle'),
      const SizedBox(height: 12),
    ];
    final List<CircleMemberState> open = circle.openMembers;
    if (open.isEmpty) {
      children.add(
        _circleText(
          'No member of the circle stands with the firm yet.',
        ),
      );
    } else {
      for (final CircleMemberState member in open) {
        final CircleInvestor? investor = circleRoster.forInvestor(
          member.investorID,
        );
        if (investor == null) {
          continue;
        }
        children.add(_memberCard(investor, member));
        children.add(const SizedBox(height: 14));
      }
    }
    children.add(const SizedBox(height: 14));
    children.add(_circlePanelHeading('Not Yet Met'));
    children.add(const SizedBox(height: 12));
    bool anyUnmet = false;
    for (final CircleInvestor investor in circleRoster.investors) {
      final CircleMemberState? member = circle.memberFor(investor.id);
      if (member != null && member.isOpen) {
        continue;
      }
      if (!investor.spanOpenOn(_today)) {
        continue;
      }
      final GameDate? closing = investor.closingDate;
      if (closing != null && closing.compareTo(_today) <= 0) {
        continue;
      }
      if (member != null &&
          !member.isOpen &&
          closing != null &&
          member.account.closedOn == closing) {
        continue;
      }
      anyUnmet = true;
      children.add(
        _unmetCard(investor, circle, book, clientRoster, circleRoster, facts),
      );
      children.add(const SizedBox(height: 14));
    }
    if (!anyUnmet) {
      children.add(
        _circleText('Every name the era offers stands met.'),
      );
    }
    final List<CircleMemberState> closed = <CircleMemberState>[
      for (final CircleMemberState member in circle.members)
        if (!member.isOpen) member,
    ];
    if (closed.isNotEmpty) {
      children.add(const SizedBox(height: 14));
      children.add(_circlePanelHeading('The Record'));
      children.add(const SizedBox(height: 12));
      for (final CircleMemberState member in closed) {
        final CircleInvestor? investor = circleRoster.forInvestor(
          member.investorID,
        );
        if (investor == null) {
          continue;
        }
        children.add(_recordCard(investor, member));
        children.add(const SizedBox(height: 14));
      }
      final int? warmth = circle.warmthCarried;
      if (warmth != null) {
        children.add(
          _circleText(
            'The warmed name of the firm — the highest regard a '
            'member carried away, ${circleRegardWord(warmth)} — stands '
            'in the record for the next era circle to read.',
            size: 15,
          ),
        );
      }
    }
    children.add(const SizedBox(height: 20));
    children.add(
      Center(
        child: DeskPlaque(
          label: 'Back to Office',
          width: 300,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Future<void> _refresh() async {
    try {
      await reconcileSessionCircle(_session);
    } catch (_) {
      // The page reads the circle as it stands.
    }
    if (mounted) {
      setState(() {});
    }
  }

  /// One member's card: his regard in the circle's words, his
  /// account's standing figures, and the door to his page.
  Widget _memberCard(CircleInvestor investor, CircleMemberState member) {
    final ClientAccountState account = member.account;
    final int holdings = account.holdingsValueCents(
      pack: _engine.pack,
      asOf: _today,
    );
    return _circlePanel(
      children: <Widget>[
        _circlePanelHeading(investor.name),
        const SizedBox(height: 4),
        _circleText(
          'His regard for the firm: '
          '${circleRegardWord(account.standing)}.',
        ),
        _circleText(
          'His account holds ${formatCents(account.cashCents)} in '
          'cash and ${formatCents(holdings)} in shares — '
          '${formatCents(account.cashCents + holdings)} in all, '
          'his money, held apart, never the money of the firm.',
          size: 15,
        ),
        if (member.standingOffer != null)
          _circleText(
            'His counsel over ${member.standingOffer!.companyName} '
            'stands open on his page.',
            size: 15,
          ),
        const SizedBox(height: 10),
        Center(
          child: DeskPlaque(
            label: 'Meet With ${investor.name}',
            width: 300,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) {
                    return CircleMemberPage(
                      session: _session,
                      investorID: investor.id,
                    );
                  },
                ),
              ).then((_) {
                if (mounted) {
                  setState(() {});
                }
              });
            },
          ),
        ),
      ],
    );
  }

  /// One unmet investor's card: who he is, and what
  /// introduction he requires, route by route, in words from
  /// the morning's real state.
  Widget _unmetCard(
    CircleInvestor investor,
    InnerCircleState circle,
    ClientBookState book,
    ClientRoster clientRoster,
    CircleRoster circleRoster,
    CircleFacts facts,
  ) {
    final List<Widget> lines = <Widget>[
      _circlePanelHeading(investor.name),
      const SizedBox(height: 4),
      _circleText(investor.knownFor, size: 15),
      _circleText(investor.connection, size: 15),
      const SizedBox(height: 6),
    ];
    final CircleMemberState? former = circle.memberFor(investor.id);
    if (former != null && !former.isOpen) {
      lines.add(
        _circleText(
          'He closed his account once, when his regard emptied. '
          'The record of that standing stands on this page '
          'below.',
          size: 15,
        ),
      );
    }
    if (circle.isWithdrawn(investor.id, _today)) {
      // The house his business went to, where the departure
      // named one (the rivals build): stated from the
      // circle's own record and the seated street, never
      // invented on the page.
      final String? withdrawnHouseID = circle.withdrawnTo[investor.id];
      final RivalHouse? withdrawnHouse = withdrawnHouseID == null
          ? null
          : _session.rivals?.houseFor(withdrawnHouseID);
      lines.add(
        _circleText(
          withdrawnHouse == null
              ? 'He has taken his account to another house for now. '
                  'The door opens again in '
                  '${formatMonthYear(circle.withdrawnUntil[investor.id]!)}.'
              : 'He has taken his account to ${withdrawnHouse.name} '
                  'for now. The door opens again in '
                  '${formatMonthYear(circle.withdrawnUntil[investor.id]!)}.',
          size: 15,
        ),
      );
      return _circlePanel(children: lines);
    }
    final IntroductionStatus status = introductionStatus(
      investor: investor,
      circle: circle,
      book: book,
      clientRoster: clientRoster,
      circleRoster: circleRoster,
      facts: facts,
    );
    for (final String clientID in investor.bridgesClients) {
      final ClientPerson? person = clientRoster.forClient(clientID);
      if (person == null) {
        continue;
      }
      final ClientAccountState? account = book.accountFor(clientID);
      if (account == null || account.isClosed) {
        lines.add(
          _circleText(
            'Through ${person.name}: that name does not stand '
            'in your book.',
            size: 15,
          ),
        );
      } else if (account.standing >= kCircleBridgeStanding) {
        lines.add(
          _circleText(
            'Through ${person.name}: he stands in your book at '
            '${clientStandingWord(account.standing)} standing, '
            'and the introduction stands ready.',
            size: 15,
          ),
        );
      } else {
        lines.add(
          _circleText(
            'Through ${person.name}: he stands in your book at '
            '${clientStandingWord(account.standing)} standing; '
            'an introduction asks a standing in the trusted '
            'country, higher than he stands today.',
            size: 15,
          ),
        );
      }
    }
    for (final String memberID in investor.bridgesCircle) {
      final CircleInvestor? bridge = circleRoster.forInvestor(memberID);
      if (bridge == null) {
        continue;
      }
      final CircleMemberState? bridgeMember = circle.memberFor(memberID);
      lines.add(
        _circleText(
          bridgeMember != null && bridgeMember.isOpen
              ? 'Through ${bridge.name} of the circle: he stands '
                  'in the circle, and the introduction stands ready.'
              : 'Through ${bridge.name} of the circle: he does '
                  'not stand in the circle yet.',
          size: 15,
        ),
      );
    }
    final ({int netWorthCents, int seasons})? threshold =
        kCircleStandingThresholds[investor.id];
    if (threshold != null) {
      if (facts.hasStain) {
        lines.add(
          _circleText(
            'By the firm standing alone: a bankruptcy stain '
            'stands in the firm record, and it bars this road '
            'whatever the figures say.',
            size: 15,
          ),
        );
      } else {
        lines.add(
          _circleText(
            'By the firm standing alone: he asks a house worth '
            '${formatCents(threshold.netWorthCents)} with '
            '${threshold.seasons} '
            '${threshold.seasons == 1 ? 'season' : 'seasons'} '
            'survived. The firm stands at '
            '${formatCents(facts.netWorthCents)} with '
            '${facts.seasonsSurvived} '
            '${facts.seasonsSurvived == 1 ? 'season' : 'seasons'}.',
            size: 15,
          ),
        );
      }
    }
    if (investor.marketRouteLabel != null) {
      lines.add(
        _circleText(
          status.marketReady
              ? 'In the market he is known for — '
                  '${investor.marketRouteLabel} — the firm holds '
                  'shares, and the road stands open.'
              : 'In the market he is known for — '
                  '${investor.marketRouteLabel} — the firm holds '
                  'no shares yet.',
          size: 15,
        ),
      );
    }
    if (status.meetable) {
      lines.add(const SizedBox(height: 10));
      lines.add(
        Center(
          child: DeskPlaque(
            label: 'Seek the Meeting',
            width: 300,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) {
                    return CircleMeetingPage(
                      session: _session,
                      investorID: investor.id,
                    );
                  },
                ),
              ).then((_) {
                if (mounted) {
                  setState(() {});
                }
              });
            },
          ),
        ),
      );
    }
    return _circlePanel(children: lines);
  }

  /// One exited member's record: the exit in the record's
  /// words, and the regard he carried away.
  Widget _recordCard(CircleInvestor investor, CircleMemberState member) {
    return _circlePanel(
      children: <Widget>[
        _circlePanelHeading(investor.name),
        const SizedBox(height: 4),
        _circleText(investor.exitLine, size: 15),
        _circleText(
          'His final regard stood at '
          '${circleRegardWord(member.account.standing)}.',
          size: 15,
        ),
      ],
    );
  }
}

/// The meeting itself (Decision 85): the investor states his
/// terms, and the player accepts them or declines the meeting
/// — the two acts the regard law and the withdrawal law read.
class CircleMeetingPage extends StatefulWidget {
  const CircleMeetingPage({
    super.key,
    required this.session,
    required this.investorID,
  });

  final FirmSession session;
  final String investorID;

  @override
  State<CircleMeetingPage> createState() => _CircleMeetingPageState();
}

class _CircleMeetingPageState extends State<CircleMeetingPage> {
  FirmSession get _session => widget.session;
  GameDate get _today => _session.engine.clock.currentDate;

  CircleRoster? _circleRoster;
  LineBanks? _banks;
  String? _outcomeLine;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      _circleRoster = await loadCircleRoster();
      _banks = await loadLineBanks();
    } catch (_) {
      // The gate proved the files in this run.
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'The Meeting',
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
                  vertical: 28,
                ),
                child: _body(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    final CircleRoster? circleRoster = _circleRoster;
    final LineBanks? banks = _banks;
    final InnerCircleState? circle = _session.circle;
    final MessageTrayState? tray = _session.messageTray;
    final CircleInvestor? investor = circleRoster?.forInvestor(
      widget.investorID,
    );
    if (circleRoster == null ||
        banks == null ||
        circle == null ||
        tray == null ||
        investor == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          'The meeting is being arranged…',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown),
        ),
      );
    }
    final String? outcome = _outcomeLine;
    if (outcome != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _circlePanel(
            children: <Widget>[
              _circlePanelHeading(investor.name),
              const SizedBox(height: 6),
              _circleText(outcome),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: DeskPlaque(
              label: 'Back to the Inner Circle',
              width: 300,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _circlePanel(
          children: <Widget>[
            _circlePanelHeading(investor.name),
            const SizedBox(height: 6),
            _circleText(investor.knownFor, size: 15),
            const SizedBox(height: 8),
            _circleText(investor.biographyAsOf(_today)),
            const SizedBox(height: 12),
            _circlePanelHeading('His Terms'),
            const SizedBox(height: 4),
            _circleText(investor.terms),
            const SizedBox(height: 8),
            _circleText(
              'His account would open with '
              '${formatCents(investor.accountScale.seatCashCents)} '
              'of his own money, held apart, never the money of '
              'the firm, and his regard seated at '
              '${circleRegardWord(kCircleRegardSeated)}.',
              size: 15,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: DeskPlaque(
            label: 'Accept His Terms',
            width: 300,
            onPressed: () async {
              acceptCircleMeeting(
                circle: circle,
                investor: investor,
                today: _today,
                tray: tray,
                banks: banks,
                firmSeed: _session.engine.config.seed,
                firmName: _session.firmName,
              );
              await _session.saveNow();
              if (mounted) {
                setState(() {
                  _outcomeLine = 'The meeting is taken. '
                      '${investor.name} has opened his account '
                      'with the firm, and his regard stands at '
                      '${circleRegardWord(circle.memberFor(investor.id)!.account.standing)}. '
                      'His page stands in the circle, above.';
                });
              }
            },
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: DeskPlaque(
            label: 'Decline the Meeting',
            width: 300,
            onPressed: () async {
              final RivalHouse? house = declineCircleMeeting(
                circle: circle,
                investor: investor,
                today: _today,
                tray: tray,
                banks: banks,
                firmSeed: _session.engine.config.seed,
                rivals: _session.rivals,
              );
              await _session.saveNow();
              if (mounted) {
                setState(() {
                  _outcomeLine = house == null
                      ? 'The meeting is declined. '
                          '${investor.name} has taken his account to '
                          'another house for now; the door may open '
                          'again, and regard, when it comes, will be '
                          'earned by conduct.'
                      : 'The meeting is declined. '
                          '${investor.name} has taken his account to '
                          '${house.name} for now; the door may open '
                          'again, and regard, when it comes, will be '
                          'earned by conduct.';
                });
              }
            },
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: DeskPlaque(
            label: 'Back to the Inner Circle',
            width: 300,
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }
}

/// One member's page: his life as the record stands at this
/// morning, his regard and its history, his account, and the
/// counsel conversation (Decisions 86 and 87). Counsel stands
/// only at the top band; below it the page states plainly why,
/// and at the lowest band it carries his warning in his own
/// standing words (Decision 88: the warnings are honest and
/// early). Where counsel stands, the three asks stand as
/// plaques; the counsel given names a real company at its
/// morning price, and the working of it is the player's act on
/// the counsel card — the conversation prepares, the player's
/// hand works, exactly as at the assistant's desk.
class CircleMemberPage extends StatefulWidget {
  const CircleMemberPage({
    super.key,
    required this.session,
    required this.investorID,
  });

  final FirmSession session;
  final String investorID;

  @override
  State<CircleMemberPage> createState() => _CircleMemberPageState();
}

class _CircleMemberPageState extends State<CircleMemberPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => widget.session.engine;
  GameDate get _today => _engine.clock.currentDate;

  CircleRoster? _circleRoster;
  LineBanks? _banks;
  bool _ready = false;

  /// Whether the company choice stands open for a company ask.
  bool _choosingCompany = false;

  /// The line the page states for the counsel act of this
  /// visit — a working's figures, a heeding, or a refusal —
  /// standing where the act happened for the visit's length,
  /// as the assistant's desk states its workings.
  String? _counselActLine;

  @override
  void initState() {
    super.initState();
    _session.onSaveError = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    };
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      await reconcileSessionCircle(_session);
      _circleRoster = await loadCircleRoster();
      _banks = await loadLineBanks();
    } catch (_) {
      // The gate proved the files in this run.
    }
    if (mounted) {
      setState(() {
        _ready = true;
      });
    }
  }

  CircleInvestor? get _investor => _circleRoster?.forInvestor(
        widget.investorID,
      );

  CircleMemberState? get _member => _session.circle?.memberFor(
        widget.investorID,
      );

  @override
  Widget build(BuildContext context) {
    final CircleInvestor? investor = _investor;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          investor?.name ?? 'The Inner Circle',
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
                  vertical: 28,
                ),
                child: _body(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    final CircleInvestor? investor = _investor;
    final CircleMemberState? member = _member;
    final LineBanks? banks = _banks;
    if (!_ready || investor == null || member == null || banks == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          'Reading his page…',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown),
        ),
      );
    }
    final ClientAccountState account = member.account;
    final List<Widget> children = <Widget>[
      Text(
        'In-Game Date • ${formatMonthYear(_today)}',
        textAlign: TextAlign.center,
        style: brandSerif(
          fontSize: 14,
          color: kInkBrown.withValues(alpha: 0.8),
          letterSpacing: 2.5,
        ),
      ),
      const SizedBox(height: 16),
      AdvanceControl(
        session: _session,
        paperBackLabel: 'Back to ${investor.name}',
        onChanged: () {
          unawaited(_load());
        },
      ),
      const SizedBox(height: 24),
      _circlePanel(
        children: <Widget>[
          _circlePanelHeading('The Life So Far'),
          const SizedBox(height: 6),
          _circleText(investor.biographyAsOf(_today)),
        ],
      ),
      const SizedBox(height: 20),
      _circlePanel(
        children: <Widget>[
          _circlePanelHeading('His Regard'),
          const SizedBox(height: 4),
          _circleText(
            'He holds the firm as '
            '${circleRegardWord(account.standing)}.',
          ),
          _circleText('His terms: ${investor.terms}', size: 15),
          for (final ClientHistoryEntry entry in account.history)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    formatFullDate(entry.date),
                    style: brandSerif(
                      fontSize: 12.5,
                      color: kInkBrown.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    entry.text,
                    style: brandSerif(
                      fontSize: 15.5,
                      color: kInkBrown,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 20),
      _accountPanel(investor, member),
      const SizedBox(height: 20),
      _circlePanel(
        children: <Widget>[
          _circlePanelHeading('His Counsel'),
          const SizedBox(height: 6),
          _circleText(investor.counselCharacter),
          if (investor.contraryNote != null) ...<Widget>[
            const SizedBox(height: 8),
            _circleText(investor.contraryNote!),
          ],
        ],
      ),
      const SizedBox(height: 20),
      ..._counselSection(investor, member, banks),
      const SizedBox(height: 20),
      Center(
        child: DeskPlaque(
          label: 'Back to the Inner Circle',
          width: 300,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  /// His account in the portfolio's presentation (Decision
  /// 98): cash, holdings at the morning's prices with the
  /// urged shares stated where they stand, and the whole.
  Widget _accountPanel(CircleInvestor investor, CircleMemberState member) {
    final ClientAccountState account = member.account;
    final List<Widget> lines = <Widget>[
      _circlePanelHeading('His Account'),
      const SizedBox(height: 4),
      _circleText(
        'Cash: ${formatCents(account.cashCents)}. '
        'The account in all: '
        '${formatCents(account.accountValueCents(pack: _engine.pack, asOf: _today))}.',
        size: 15,
      ),
    ];
    if (account.holdings.isEmpty) {
      lines.add(_circleText('He holds no shares yet.', size: 15));
    }
    for (final MapEntry<String, ClientHolding> entry
        in account.holdings.entries) {
      final Company? company = _engine.pack.company(entry.key);
      final PricePoint? point = _engine.pack.priceOf(
        entry.key,
        asOf: _today,
      );
      final int value = point == null
          ? 0
          : point.closeEighths.settlementCents(shares: entry.value.shares);
      lines.add(
        _circleText(
          '${company?.name ?? entry.key}: ${entry.value.shares} '
          'shares, ${formatCents(value)} at this morning price.',
          size: 15,
        ),
      );
      if (entry.value.urgedShares > 0) {
        lines.add(
          _circleText(
            'Of these, ${entry.value.urgedShares} shares stand '
            'as the firm urged them, on his counsel.',
            size: 15,
          ),
        );
      }
    }
    if (account.isClosed) {
      lines.add(
        _circleText(
          'The account closed on '
          '${formatFullDate(account.closedOn!)}.',
          size: 15,
        ),
      );
    }
    return _circlePanel(children: lines);
  }

  /// The counsel section: closed where the account is closed
  /// or the band is below a confidant's; the standing counsel
  /// card where counsel stands; the three asks where none
  /// stands and the band allows.
  List<Widget> _counselSection(
    CircleInvestor investor,
    CircleMemberState member,
    LineBanks banks,
  ) {
    final ClientAccountState account = member.account;
    if (account.isClosed) {
      return <Widget>[
        _circlePanel(
          children: <Widget>[
            _circlePanelHeading('Counsel'),
            const SizedBox(height: 6),
            _circleText(
              'The account is closed, and the counsel closed '
              'with it. What he taught the firm stands in the '
              'record above.',
            ),
          ],
        ),
      ];
    }
    if (account.standing < kCircleRegardConfidant) {
      final List<Widget> lines = <Widget>[
        _circlePanelHeading('Counsel'),
        const SizedBox(height: 6),
        _circleText(
          'Counsel is a confidant gift. ${investor.name} gives '
          'his read of the market only where his regard stands '
          'at A Confidant; today it stands at '
          '${circleRegardWord(account.standing)}. Service '
          'builds it: capacity kept for him, his business '
          'handled well, the firm standing straight.',
        ),
      ];
      if (account.standing < kCircleRegardTrusted) {
        lines.add(const SizedBox(height: 8));
        lines.add(
          _circleText(
            'He says plainly what is wanting: the service of '
            'this house has not yet given him reason to stay.',
          ),
        );
      }
      return <Widget>[_circlePanel(children: lines)];
    }
    final CounselOffer? offer = member.standingOffer;
    if (offer != null) {
      return <Widget>[_counselCard(investor, member, offer)];
    }
    if (_choosingCompany) {
      return <Widget>[_companyChoice(investor, member, banks)];
    }
    final List<Widget> children = <Widget>[
      _circlePanelHeading('Counsel'),
      const SizedBox(height: 6),
      _circleText(
        'His regard stands at A Confidant, and his counsel '
        'stands open to the firm. Ask, and he answers in his '
        'own voice, from this morning state and no later.',
      ),
      const SizedBox(height: 12),
      Center(
        child: DeskPlaque(
          label: 'Ask About the Market',
          width: 300,
          onPressed: () {
            unawaited(_ask(investor, member, banks, CounselAsk.market));
          },
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: DeskPlaque(
          label: 'Ask About a Company',
          width: 300,
          onPressed: () {
            setState(() {
              _choosingCompany = true;
            });
          },
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: DeskPlaque(
          label: 'Ask About the Firm Book',
          width: 300,
          onPressed: () {
            unawaited(_ask(investor, member, banks, CounselAsk.book));
          },
        ),
      ),
    ];
    if (_counselActLine != null) {
      children.add(const SizedBox(height: 12));
      children.add(_circleText(_counselActLine!, size: 15));
    }
    return <Widget>[_circlePanel(children: children)];
  }

  /// The company choice for a company ask: the companies he
  /// knows (or the whole board, where the record gives him the
  /// tape itself), each at its morning price; a name with no
  /// price this morning cannot be asked after, and is not
  /// offered.
  Widget _companyChoice(
    CircleInvestor investor,
    CircleMemberState member,
    LineBanks banks,
  ) {
    final List<String> field = investor.affinityCompanies.isEmpty
        ? <String>[
            for (final Company company in _engine.pack.companies)
              company.id,
          ]
        : investor.affinityCompanies;
    final List<Widget> children = <Widget>[
      _circlePanelHeading('Ask About a Company'),
      const SizedBox(height: 6),
      _circleText(
        'Name the company, and he gives his read of it at this '
        'morning price.',
      ),
      const SizedBox(height: 12),
    ];
    bool any = false;
    for (final String companyID in field) {
      final PricePoint? point = _engine.pack.priceOf(
        companyID,
        asOf: _today,
      );
      final Company? company = _engine.pack.company(companyID);
      if (point == null || company == null) {
        continue;
      }
      any = true;
      children.add(
        Center(
          child: DeskPlaque(
            label: '${company.name} — '
                '${formatPriceEighths(point.closeEighths)}',
            width: 340,
            onPressed: () {
              unawaited(
                _ask(
                  investor,
                  member,
                  banks,
                  CounselAsk.company,
                  companyID: companyID,
                ),
              );
            },
          ),
        ),
      );
      children.add(const SizedBox(height: 10));
    }
    if (!any) {
      children.add(
        _circleText(
          'No company he knows carries a price this morning.',
          size: 15,
        ),
      );
    }
    children.add(
      Center(
        child: DeskPlaque(
          label: 'Back to the Asks',
          width: 300,
          onPressed: () {
            setState(() {
              _choosingCompany = false;
            });
          },
        ),
      ),
    );
    return _circlePanel(children: children);
  }

  /// Deals one counsel at an ask and stands it in his state:
  /// the conversation prepares — nothing moves but the words.
  Future<void> _ask(
    CircleInvestor investor,
    CircleMemberState member,
    LineBanks banks,
    CounselAsk ask, {
    String? companyID,
  }) async {
    final CounselOffer? offer = makeCounsel(
      investor: investor,
      member: member,
      ask: ask,
      banks: banks,
      firmSeed: _engine.config.seed,
      pack: _engine.pack,
      today: _today,
      firmPortfolio: _engine.firmPortfolio,
      companyID: companyID,
    );
    if (offer == null) {
      if (mounted) {
        setState(() {
          _choosingCompany = false;
          _counselActLine = 'He has no counsel to give on that '
              'this morning: no company he knows carries a price '
              'the house can see.';
        });
      }
      return;
    }
    member.counsels.add(offer);
    await _session.saveNow();
    if (mounted) {
      setState(() {
        _choosingCompany = false;
        _counselActLine = null;
      });
    }
  }

  /// The standing counsel's card: his words, the course they
  /// commend at this morning's figures, the morning the
  /// counsel lapses, and the player's act — work the order, or
  /// heed the warning where his word runs contrary.
  Widget _counselCard(
    CircleInvestor investor,
    CircleMemberState member,
    CounselOffer offer,
  ) {
    final ClientAccountState account = member.account;
    final List<Widget> children = <Widget>[
      _circlePanelHeading('Counsel'),
      const SizedBox(height: 6),
      _circleText(
        offer.volunteered
            ? 'He sends word unasked, on '
                '${formatFullDate(offer.dealtOn)}:'
            : 'His counsel, given on '
                '${formatFullDate(offer.dealtOn)}:',
        size: 15,
      ),
      const SizedBox(height: 6),
      _circleText('“${offer.text}”'),
      const SizedBox(height: 10),
    ];
    if (investor.counselInverted) {
      children.add(
        _circleText(
          'The course his counsel teaches is the other one: '
          'stand away from ${offer.companyName}. No ticket is '
          'prepared on his word, and no lot is ever marked on '
          'it — the firm takes the warning, not the trade.',
        ),
      );
      children.add(const SizedBox(height: 8));
      children.add(
        _circleText(
          'The counsel stands until '
          '${formatFullDate(offer.expiresOn)}; unfollowed past '
          'that morning, it lapses, and his regard will feel '
          'the neglect.',
          size: 15,
        ),
      );
      children.add(const SizedBox(height: 12));
      children.add(
        Center(
          child: DeskPlaque(
            label: 'Heed the Warning',
            width: 300,
            onPressed: () {
              unawaited(_follow(investor, member, offer));
            },
          ),
        ),
      );
    } else {
      final PreparedTicket ticket = PreparedTicket(
        id: offer.id,
        clientID: investor.id,
        companyID: offer.companyID,
        shares: offer.shares,
        createdOn: offer.dealtOn,
        sourceItemID: offer.id,
        origin: TicketOrigin.instruction,
      );
      final ClientTicketQuote? quote = quoteClientTicket(
        engine: _engine,
        ticket: ticket,
        house: _session.house,
      );
      if (quote == null) {
        children.add(
          _circleText(
            'No price for ${offer.companyName} stands visible '
            'this morning, so the order cannot be worked today.',
          ),
        );
      } else {
        children.add(
          _circleText(
            'The course it commends: buy ${offer.shares} shares '
            'of ${offer.companyName} for his account, at this '
            'morning price of '
            '${formatPriceEighths(quote.pricePerShare)} a share '
            '— ${formatCents(quote.tradeValueCents)} in shares '
            'and ${formatCents(quote.commissionCents)} in '
            'commission, ${formatCents(quote.totalCostCents)} '
            'in all, against the '
            '${formatCents(account.cashCents)} his account '
            'holds in cash. The lot, if worked, stands as the '
            'firm urged it, on his counsel.',
          ),
        );
        children.add(const SizedBox(height: 8));
        children.add(
          _circleText(
            'The counsel stands until '
            '${formatFullDate(offer.expiresOn)}; unfollowed '
            'past that morning, it lapses, and his regard will '
            'feel the neglect.',
            size: 15,
          ),
        );
        children.add(const SizedBox(height: 12));
        children.add(
          Center(
            child: DeskPlaque(
              label: 'Work the Order',
              width: 300,
              onPressed: () {
                unawaited(_follow(investor, member, offer));
              },
            ),
          ),
        );
      }
    }
    if (_counselActLine != null) {
      children.add(const SizedBox(height: 12));
      children.add(_circleText(_counselActLine!, size: 15));
    }
    return _circlePanel(children: children);
  }

  /// Follows the standing counsel — the player's act — and
  /// states the ending where it happened: the fill's figures,
  /// the heeding, or the refusal in words.
  Future<void> _follow(
    CircleInvestor investor,
    CircleMemberState member,
    CounselOffer offer,
  ) async {
    final CounselFollowResult result = followCounsel(
      engine: _engine,
      member: member,
      investor: investor,
      offer: offer,
      today: _today,
      house: _session.house,
    );
    final String line;
    switch (result.outcome) {
      case CounselFollowOutcome.worked:
        final OrderFill fill = result.fill!;
        line = 'Worked: bought ${fill.order.shares} shares of '
            '${offer.companyName} at '
            '${formatPriceEighths(fill.pricePerShare)} a share '
            'for his account. The lot stands as the firm urged '
            'it, on his counsel, and the settlement at its sale '
            'will judge it.';
      case CounselFollowOutcome.heeded:
        line = 'Heeded: the house stood away from '
            '${offer.companyName}, as his counsel teaches, and '
            'he knows the warning was taken.';
      case CounselFollowOutcome.insufficientFunds:
        line = 'His account cannot cover the order this '
            'morning. Nothing moved, and the counsel stands.';
      case CounselFollowOutcome.noVisiblePrice:
        line = 'No price for ${offer.companyName} stands '
            'visible this morning. Nothing moved, and the '
            'counsel stands.';
      case CounselFollowOutcome.notStanding:
        line = 'That counsel no longer stands.';
      case CounselFollowOutcome.accountClosed:
        line = 'His account stands closed.';
    }
    await _session.saveNow();
    if (mounted) {
      setState(() {
        _counselActLine = line;
      });
    }
  }
}
