// Stocks Dynasty — the assistant conversation: the firm's
// memory, asked and answered, and the desk where her
// preparations wait for the player's hand.
//
// Decision 97 (Gregory, Dec 8, 2026): the assistant is the
// firm's memory. Outside the tour the player may ask her for
// the state of the house in her own words — the cash and the
// book, which clients are content or cooling and why, what the
// tray wants answered, what the paper says this morning — and
// asking her how anything works is the help system, in
// character. She also ACTS, in one bounded form: she prepares
// the act and presents it at its real control for the player's
// confirming hand — the reply drafted in the client's file for
// approval, the ticket made out from a client's letter. She
// executes nothing herself; nothing irreversible ever happens
// on her reading of a sentence. Every figure she speaks is read
// from the firm's real state at the morning she is asked, and
// her framings are the variation engine's (Decision 89), seeded
// by the firm and the day, so her voice is hers and steady.
//
// What stands on this page: her greeting; the four questions
// the player may ask, as plaques, with her answers composed
// beneath; and her preparations, standing always — the drafted
// replies with their own Send, and the made-out tickets with
// their own Work the Order. Sending a reply and working a
// ticket are the player's acts, on the preparations themselves:
// the sending records the complaint's answer through the
// conduct law (lib/tray_state.dart); the working executes the
// order against the client's own account through the engine
// (lib/client_trading.dart), its commission landing in firm
// cash — and where the account cannot cover the order, or the
// client's style gives the firm no word to work it on, the
// ticket says so plainly and does not execute. Both write with
// the session.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'bankruptcy_state.dart';
import 'brand.dart';
import 'client_state.dart';
import 'circle.dart';
import 'circle_state.dart';
import 'client_trading.dart';
import 'clients.dart';
import 'era_state.dart';
import 'founding.dart' show formatCents, formatMonthYear;
import 'house_state.dart';
import 'news.dart';
import 'posture.dart';
import 'rivals_state.dart';
import 'saves.dart';
import 'staffing.dart';
import 'trading.dart' show formatFullDate;
import 'tray.dart';
import 'tray_state.dart';
import 'variation.dart';

/// The questions the player may ask her, in the order the desk
/// offers them.
enum AssistantTopic {
  house('The State of the House'),
  posture('The Firm\u2019s Posture'),
  answering('Who Wants Answering'),
  market('The Morning Paper'),
  help('How Things Work'),
  circle('The Inner Circle'),
  rivals('The Other Houses');

  const AssistantTopic(this.label);

  final String label;
}

/// The conversation page: her greeting, the questions, her
/// answers, and the preparations desk.
class AssistantConversationPage extends StatefulWidget {
  const AssistantConversationPage({
    super.key,
    required this.session,
    this.focusItemID,
  });

  final FirmSession session;

  /// The tray item the player came from, where they came from
  /// one: a complaint whose drafted reply they came to review.
  /// Its draft card stands first among the preparations and
  /// carries the line that names the letter it answers.
  final String? focusItemID;

  @override
  State<AssistantConversationPage> createState() =>
      _AssistantConversationPageState();
}

class _AssistantConversationPageState extends State<AssistantConversationPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => widget.session.engine;
  GameDate get _today => _engine.clock.currentDate;

  ClientRoster? _roster;
  LineBanks? _banks;
  NewsDeck? _deck;
  CircleRoster? _circleRoster;
  AssistantTopic _topic = AssistantTopic.house;

  /// The replies sent during this visit, by item id: the
  /// preparations desk states each sending where it happened,
  /// for the length of the visit.
  final Set<String> _sentThisVisit = <String>{};

  /// The tickets worked during this visit, by ticket id, with
  /// the line the desk states for each working: a worked ticket
  /// leaves the preparations, and its line stands here for the
  /// length of the visit, as a sent reply's line does.
  final Map<String, String> _workedThisVisit = <String, String>{};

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

  /// The dynasty's Legacy record, read for the recollection
  /// of a fall (lib/bankruptcy_state.dart): her memory of the
  /// books the name has closed. A record that cannot be read
  /// leaves the recollection silent — she does not invent a
  /// past.
  LegacyRecord? _legacy;

  Future<void> _load() async {
    try {
      await reconcileSessionTray(_session);
      final ClientRoster roster = await loadClientRoster();
      final LineBanks banks = await loadLineBanks();
      LegacyRecord? legacy;
      try {
        legacy = await _session.services.store.loadLegacyRecord();
      } catch (_) {
        legacy = null;
      }
      NewsDeck? deck;
      try {
        deck = await loadNewsDeck();
      } catch (_) {
        // Her read of the paper is the only thing the deck
        // feeds here; without it she says the desk holds no
        // paper, and the rest of the conversation stands.
      }
      // The circle reconciles beside the tray (the inner
      // circle build), and its roster loads with the rest: her
      // circle answer reads both, from real state.
      CircleRoster? circleRoster;
      try {
        await reconcileSessionCircle(_session);
        circleRoster = await loadCircleRoster();
      } catch (_) {
        circleRoster = null;
      }
      if (mounted) {
        setState(() {
          _roster = roster;
          _banks = banks;
          _deck = deck;
          _legacy = legacy;
          _circleRoster = circleRoster;
        });
      }
    } catch (_) {
      // As on the tray page: a failed load leaves the page at
      // its reading line rather than inventing a memory.
    }
  }

  int get _seed => _engine.config.seed;
  String get _assistantName =>
      _engine.assistant.customization.displayName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Your Assistant',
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
    final ClientRoster? roster = _roster;
    final LineBanks? banks = _banks;
    if (roster == null || banks == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          'Your assistant is gathering the book…',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown),
        ),
      );
    }
    final List<Widget> children = <Widget>[
      Semantics(
        header: true,
        child: Text(
          '$_assistantName, ${assistantRoleTitle(forYear: _today.year)}',
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 26,
            color: kBrandNavy,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        banks.pick(
          'assistantGreeting',
          seed: _seed,
          key: 'greeting:${_today.toString()}',
        ),
        textAlign: TextAlign.center,
        style: brandSerif(fontSize: 16.5, color: kInkBrown, height: 1.55),
      ),
      const SizedBox(height: 22),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: <Widget>[
          for (final AssistantTopic topic in AssistantTopic.values)
            DeskOptionPlaque(
              label: topic.label,
              selected: _topic == topic,
              onPressed: () {
                setState(() {
                  _topic = topic;
                });
              },
            ),
        ],
      ),
      const SizedBox(height: 20),
      _topicPanel(roster, banks),
    ];
    children.addAll(_preparations(roster, banks));
    children.addAll(<Widget>[
      const SizedBox(height: 28),
      Center(
        child: DeskPlaque(
          label: 'Back to Office',
          width: 300,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  /// Her answer to the standing question, composed from the
  /// firm's real state at this morning: no figure stands in it
  /// that the book, the tray, the engine, or the paper does not
  /// carry.
  Widget _topicPanel(ClientRoster roster, LineBanks banks) {
    final List<String> paragraphs;
    switch (_topic) {
      case AssistantTopic.house:
        paragraphs = _houseAnswer(roster, banks);
      case AssistantTopic.posture:
        paragraphs = _postureAnswer(roster);
      case AssistantTopic.answering:
        paragraphs = _answeringAnswer(roster, banks);
      case AssistantTopic.market:
        paragraphs = _marketAnswer(banks);
      case AssistantTopic.help:
        paragraphs = _helpAnswer();
      case AssistantTopic.circle:
        paragraphs = _circleAnswer(roster, banks);
      case AssistantTopic.rivals:
        paragraphs = _rivalsAnswer();
    }
    return _panel(
      children: <Widget>[
        _panelHeading(_topic.label),
        for (final String paragraph in paragraphs)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              paragraph,
              style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.55),
            ),
          ),
        if (_topic == AssistantTopic.answering)
          ..._answeringDoors(roster),
      ],
    );
  }

  /// The firm's posture, from the record she keeps (Decisions
  /// 11, 18, and 97): the difficulty the firm was founded
  /// under and what it governs — the founding capital, the
  /// founding book's shape from the roster record, the measure
  /// of her own guidance, the one commission law no posture
  /// bends, and what a failure would leave — closing
  /// with the choice's permanence. Every figure is read from
  /// the seated difficulty and the roster at this morning,
  /// nothing invented.
  List<String> _postureAnswer(ClientRoster roster) {
    final Difficulty difficulty = _engine.config.difficulty;
    return <String>[
      'The firm stands under the ${postureWord(difficulty)} '
          'posture, the choice made at its founding. It was '
          'founded with '
          '${formatCents(difficulty.startingCapitalCents)} of '
          'firm capital. '
          '${postureFoundingBookLine(difficulty, roster)}',
      'My guidance stands ${postureGuidanceWords(difficulty)}. '
          'Commissions follow the exchange\u2019s own published '
          'schedule at every posture — no house of this era may '
          'charge otherwise, and no posture bends the schedule.',
      'Should the firm ever fail, insolvency alone judges '
          'it — what it owes against everything it can raise '
          '— and it carries on with what remains of what it '
          'raised. The posture does not change in play: a firm '
          'that wants another posture is a new firm, founded '
          'under it.',
    ];
  }

  /// The inner circle, from its own state (Decisions 84 to
  /// 90 and 97: she is the firm's memory, and the circle's
  /// record is part of what she keeps): who stands in it and
  /// at what regard, whose counsel stands open, and who is not
  /// yet met and what introduction each one wants — every word
  /// of it read from the circle's state and the morning's
  /// facts, nothing invented.
  List<String> _circleAnswer(ClientRoster roster, LineBanks banks) {
    final InnerCircleState? circle = _session.circle;
    final CircleRoster? circleRoster = _circleRoster;
    final List<String> lines = <String>[
      banks.pick('assistantCircleFrame', seed: _seed, key: 'circle:frame'),
    ];
    if (circle == null || circleRoster == null) {
      lines.add('No circle stands with the firm yet.');
      return lines;
    }
    final List<CircleMemberState> open = circle.openMembers;
    if (open.isEmpty) {
      lines.add('No member of the circle stands with the firm yet.');
    } else {
      final List<String> parts = <String>[];
      for (final CircleMemberState member in open) {
        final CircleInvestor? investor = circleRoster.forInvestor(
          member.investorID,
        );
        if (investor == null) {
          continue;
        }
        String part =
            '${investor.name} holds the firm as '
            '${circleRegardWord(member.account.standing)}';
        final CounselOffer? offer = member.standingOffer;
        if (offer != null) {
          part = '$part, and his counsel over ${offer.companyName} '
              'stands open on his page';
        }
        parts.add(part);
      }
      lines.add('Of the circle: ${parts.join('; ')}.');
    }
    final ClientBookState? book = _session.clientBook;
    if (book != null) {
      final CircleFacts facts = circleFacts(
        engine: _engine,
        circle: circle,
        today: _today,
        bankruptcy: _session.bankruptcy,
      );
      final List<String> wanting = <String>[];
      for (final CircleInvestor investor in circleRoster.investors) {
        final CircleMemberState? member = circle.memberFor(investor.id);
        if (member != null && member.isOpen) {
          continue;
        }
        if (!investor.spanOpenOn(_today)) {
          continue;
        }
        if (circle.isWithdrawn(investor.id, _today)) {
          final String? withdrawnHouseID = circle.withdrawnTo[investor.id];
          final RivalHouse? withdrawnHouse = withdrawnHouseID == null
              ? null
              : _session.rivals?.houseFor(withdrawnHouseID);
          wanting.add(
            withdrawnHouse == null
                ? '${investor.name} has taken his account to another '
                    'house for now'
                : '${investor.name} has taken his account to '
                    '${withdrawnHouse.name} for now',
          );
          continue;
        }
        final IntroductionStatus status = introductionStatus(
          investor: investor,
          circle: circle,
          book: book,
          clientRoster: roster,
          circleRoster: circleRoster,
          facts: facts,
        );
        if (status.meetable) {
          wanting.add(
            '${investor.name} may be met now — the introduction '
            'stands ready, and the meeting waits on your word',
          );
        } else {
          wanting.add(
            '${investor.name} is not yet met, and his '
            'introduction is not yet earned',
          );
        }
      }
      if (wanting.isNotEmpty) {
        lines.add('${wanting.join('. ')}.');
      }
    }
    return lines;
  }

  /// The other houses, from the street's own state (Decisions
  /// 23, 88, and 97: she is the firm's memory, and the street
  /// is part of what she keeps): who stands against the firm
  /// and at what repute, and what neglect has sent each of
  /// them — every word of it read from the rivals' state and
  /// its ledger, nothing invented, and an empty street stated
  /// as plainly as a full one.
  List<String> _rivalsAnswer() {
    final RivalsState? rivals = _session.rivals;
    if (rivals == null) {
      return <String>['No record of the other houses stands with the firm.'];
    }
    if (!rivals.hasRivals) {
      if (rivals.seatedFromStandingConfig) {
        return <String>[
          'No rival houses stand against the firm. This firm was '
              'founded before the street was dealt at a founding, '
              'and its save carries no rivals, so the street '
              'stands empty for it.',
        ];
      }
      return <String>[
        'No rival houses stand against the firm. None were '
            'called for at the founding, and the street stands '
            'quiet.',
      ];
    }
    final List<String> lines = <String>[];
    final List<String> parts = <String>[];
    for (final RivalHouse house in rivals.houses) {
      parts.add(
        '${house.name} stands at ${clientStandingWord(house.standing)} '
        'standing',
      );
    }
    lines.add('The street against the firm: ${parts.join('; ')}.');
    if (rivals.inheritances.isEmpty) {
      lines.add(
        'Nothing of the firm\'s has gone to them. What they '
        'take, they take only where the firm lets it go — a '
        'meeting declined, an introduction left waiting, a '
        'book left unserved — and none of that stands on the '
        'record yet.',
      );
    } else {
      final List<String> taken = <String>[];
      for (final RivalInheritance entry in rivals.inheritances) {
        final RivalHouse? house = rivals.houseFor(entry.rivalID);
        if (house == null) {
          continue;
        }
        taken.add(
          entry.count > 1
              ? '${house.name} took ${entry.count} of the pooled '
                  'book\'s clients in ${formatMonthYear(entry.date)}'
              : '${house.name} took ${entry.subjectName} in '
                  '${formatMonthYear(entry.date)}',
        );
      }
      if (taken.isNotEmpty) {
        lines.add('What neglect has sent them: ${taken.join('; ')}.');
      }
    }
    return lines;
  }

  /// The state of the house: the two purses kept apart in
  /// words, the firm's own position, and the book read in its
  /// two directions — contentment first, then the cooling.
  List<String> _houseAnswer(ClientRoster roster, LineBanks banks) {
    final ClientBookState? book = _session.clientBook;
    final Portfolio portfolio = _engine.firmPortfolio;
    final int heldCompanies = portfolio.positions.values
        .where((Position position) => position.shares > 0)
        .length;
    final List<String> lines = <String>[
      banks.pick('assistantHouseFrame', seed: _seed, key: 'house:frame'),
      'The firm holds ${formatCents(portfolio.cashCents)} of its '
          'own cash, and shares in $heldCompanies '
          '${heldCompanies == 1 ? 'company' : 'companies'}.',
    ];
    if (book == null) {
      lines.add('No client book stands with the firm yet.');
      lines.addAll(_bankruptcyLines());
      lines.addAll(_eraLines());
      return lines;
    }
    lines.add(
      'For the clients, the firm holds '
      '${formatCents(book.clientCashHeldCents)} apart — their '
      'money, never the money of the firm. The pooled book '
      'counts ${book.pooled.clientCount} clients investing '
      'together, standing ${clientStandingWord(book.pooled.standing)}.',
    );
    final HouseState? house = _session.house;
    if (house != null) {
      lines.add(_staffingLine(book, house));
    }
    final List<ClientAccountState> open = book.openAccounts;
    final List<String> content = <String>[];
    final List<String> cooling = <String>[];
    for (final ClientAccountState account in open) {
      final ClientPerson? person = roster.forClient(account.clientID);
      if (person == null) {
        continue;
      }
      final String word = clientStandingWord(account.standing);
      if (word == 'Shaky') {
        cooling.add(
          '${person.name} stands Shaky. ${_coolingReason(account)}',
        );
      } else {
        content.add('${person.name} stands $word.');
      }
    }
    if (content.isNotEmpty) {
      lines.add(
        '${banks.pick('assistantContentFrame', seed: _seed, key: 'house:content')} '
        '${content.join(' ')}',
      );
    }
    if (cooling.isNotEmpty) {
      lines.add(
        '${banks.pick('assistantCoolingFrame', seed: _seed, key: 'house:cooling')} '
        '${cooling.join(' ')}',
      );
    }
    if (content.isEmpty && cooling.isEmpty) {
      lines.add('The book stands empty this morning.');
    }
    lines.addAll(_bankruptcyLines());
    lines.addAll(_eraLines());
    return lines;
  }

  /// Her recounting of the eras before her own, from the era
  /// record (Decision 97: the assistant is the firm's memory —
  /// she speaks from the record handed to her, never from
  /// invention; Decision 39: the departures she recounts were
  /// happy ones). The latest closed era is told in full; the
  /// eras before it stand counted, with the era report card in
  /// the office keeping them all. A firm in its first era
  /// hears nothing here.
  List<String> _eraLines() {
    final List<String> lines = <String>[];
    final EraState? era = _session.era;
    if (era == null || era.closedEras.isEmpty) {
      return lines;
    }
    final ClosedEraRecord closed = era.closedEras.last;
    final EraSpan span = eraSpan(closed.eraIndex);
    lines.add(
      'The books handed to me tell of the era before: '
      '${span.name}, ${span.yearsLabel}. '
      '${closed.departedAssistantName} kept this desk until '
      '${formatMonthYear(closed.endedOn)}, and the leaving '
      'was a happy one: ${closed.departedAssistantName} '
      '${closed.assistantDepartureReason}.',
    );
    if (closed.departedBrokerName != null) {
      lines.add(
        '${closed.departedBrokerName} retired at that turn, '
        'and ${closed.newBrokerName} holds the desk now.',
      );
    }
    if (closed.warmthCarriedOut != null) {
      lines.add(
        'The regard the old circle left stands '
        '${circleRegardWord(closed.warmthCarriedOut!)} — the '
        'new circle will be judged against it.',
      );
    }
    if (era.closedEras.length > 1) {
      lines.add(
        'The firm has closed ${era.closedEras.length} eras in '
        'all; the era report card in the office keeps every '
        'one of them.',
      );
    }
    return lines;
  }

  /// The staff of the house, from the household's own record
  /// (Decisions 34 and 97: she states the roster as it stands
  /// — who serves, what book each one carries, and the strain
  /// where the book stands over the staff's capacity).
  String _staffingLine(ClientBookState book, HouseState house) {
    final List<String> parts = <String>[];
    for (final StaffBroker broker in house.brokers) {
      final int load = keyLoadForBroker(book, broker.brokerID);
      String part =
          '${broker.name} serves $load '
          '${load == 1 ? 'key client' : 'key clients'}';
      if (brokerIDOfPooled(book.pooled) == broker.brokerID) {
        part = '$part and the pooled book';
      }
      parts.add(part);
    }
    String line =
        'The staff stands at ${house.brokers.length}: '
        '${parts.join('; ')}.';
    if (bookOverCapacity(house: house, book: book)) {
      line =
          '$line The book stands larger than the staff can '
          'serve well, and the strain will tell on standing.';
    }
    return line;
  }

  /// Her recollection of the name's falls, from the real
  /// records (Decision 97: she speaks from what stands, never
  /// from invention): this firm's own record of a fall it
  /// carried on from, and the dynasty's Legacy record of the
  /// book the name closed and began again. A firm that has
  /// never fallen hears nothing here.
  List<String> _bankruptcyLines() {
    final List<String> lines = <String>[];
    final BankruptcyState? record = _session.bankruptcy;
    final BankruptcyEvent? last = record?.lastEvent;
    if (last != null && last.road == BankruptcyRoad.carryOn) {
      lines.add(
        'The firm fell once, in '
        '${formatMonthYear(last.judgment.judgedOn)}, and '
        'carried on smaller — the standing we lost that '
        'morning is still being earned back.',
      );
    }
    final LegacyEntry? closing = _legacy?.lastClosingForName(
      _session.firmName,
    );
    if (closing != null) {
      lines.add(
        'The name has closed a book before: the old firm '
        'under ${closing.headBrokerName} fell in '
        '${formatMonthYear(closing.closedOn)}, and this '
        'book opened in its place that '
        '${formatMonthYear(closing.restartedOn)}.',
      );
    }
    return lines;
  }

  /// Why a cooling client cools, from the relationship's own
  /// record: the latest line of the account's history that the
  /// tray's conduct wrote, or the plain standing where the
  /// record gives no plainer cause.
  String _coolingReason(ClientAccountState account) {
    for (final ClientHistoryEntry entry in account.history.reversed) {
      if (entry.text == kTrayUnansweredLine) {
        return 'A letter went unanswered past its patience, and '
            'the standing felt it.';
      }
    }
    return 'The standing has been slipping, and a letter of '
        'attention would do no harm.';
  }

  /// What the tray wants answered: the open decisions in the
  /// order their patience runs out, each with its morning
  /// named — and the doors to their letters beneath.
  List<String> _answeringAnswer(ClientRoster roster, LineBanks banks) {
    final MessageTrayState? tray = _session.messageTray;
    final List<String> lines = <String>[
      banks.pick('assistantTrayFrame', seed: _seed, key: 'tray:frame'),
    ];
    if (tray == null || tray.items.isEmpty) {
      lines.add('The tray stands empty. Nothing wants answering.');
      return lines;
    }
    final int unread = tray.unreadCount;
    lines.add(
      unread == 0
          ? 'Every letter in the tray has been read.'
          : '$unread ${unread == 1 ? 'letter stands' : 'letters stand'} '
                'unread.',
    );
    final List<TrayItem> pending = tray.pendingDecisions;
    if (pending.isEmpty) {
      lines.add('No letter in the tray wants a decision today.');
      return lines;
    }
    for (final TrayItem item in pending) {
      final String sender = item.clientID == null
          ? 'The House'
          : (roster.forClient(item.clientID!)?.name ?? 'A client');
      lines.add(
        '${item.subject} — from $sender, wanting an answer by '
        '${formatFullDate(item.deadline!)}.',
      );
    }
    return lines;
  }

  /// The doors beneath the answering answer: each open decision
  /// opens its own letter, where its answers stand.
  List<Widget> _answeringDoors(ClientRoster roster) {
    final MessageTrayState? tray = _session.messageTray;
    if (tray == null) {
      return const <Widget>[];
    }
    return <Widget>[
      for (final TrayItem item in tray.pendingDecisions)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Center(
            child: DeskPlaque(
              label: 'Read: ${item.subject}',
              width: 420,
              onPressed: () {
                unawaited(_openItem(item));
              },
            ),
          ),
        ),
    ];
  }

  Future<void> _openItem(TrayItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return TrayItemPage(session: _session, itemID: item.id);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  /// Her read of the paper: the latest issue on the desk, its
  /// headlines in brief — her read, in date, a good clerk's
  /// read, and never a word past the morning.
  List<String> _marketAnswer(LineBanks banks) {
    final NewsDeck? deck = _deck;
    final List<String> lines = <String>[
      banks.pick('assistantMarketFrame', seed: _seed, key: 'market:frame'),
    ];
    if (deck == null) {
      lines.add('No paper stands on the desk for me to read.');
      return lines;
    }
    final List<NewsItem> visible = deck.itemsOnOrBefore(_today);
    if (visible.isEmpty) {
      lines.add('No paper has reached the desk yet in this span.');
      return lines;
    }
    final GameDate latest = visible.last.date;
    final List<NewsItem> issue = <NewsItem>[
      for (final NewsItem item in visible)
        if (item.date == latest) item,
    ];
    lines.add('The latest paper on the desk is the issue of '
        '${formatFullDate(latest)}:');
    for (final NewsItem item in issue.take(3)) {
      lines.add('${item.headline}.');
    }
    if (issue.length > 3) {
      lines.add('The issue carries ${issue.length} items in all.');
    }
    return lines;
  }

  /// The help system, in character: three plain explanations,
  /// in her voice, of the tray, the preparations, and standing.
  List<String> _helpAnswer() {
    return const <String>[
      'The tray holds every letter the firm receives, in three '
          'kinds: correspondence from the clients, memoranda of '
          'the house, and letters of color, which ask nothing '
          'and tell you how a client feels before any figure '
          'moves. Reading costs the firm no time at all.',
      'Some letters carry a decision. Answer before the '
          'morning the letter names, and the client feels the '
          'attention; leave one unanswered past that morning, '
          'and the standing slips, as the book records. An '
          'accepted instruction stands on the client page from '
          'the day you accept it.',
      'When a letter asks the firm to act, I prepare the act '
          'and lay it here: a reply drafted for your review, a '
          'ticket made out from the letter. I execute nothing. '
          'The sending, and every order, wait on your own hand '
          'at the real control — that is the rule of this desk, '
          'and I keep it gladly.',
    ];
  }

  /// The preparations desk: the drafted replies, each with its
  /// own Send, and the made-out tickets, each with the plain
  /// statement of what it waits on. The focused letter's draft
  /// stands first, with the line that names it.
  List<Widget> _preparations(ClientRoster roster, LineBanks banks) {
    final MessageTrayState? tray = _session.messageTray;
    final ClientBookState? book = _session.clientBook;
    if (tray == null || book == null) {
      return const <Widget>[];
    }
    final List<TrayItem> drafts = tray.openComplaints;
    final List<PreparedTicket> tickets = tray.preparations;
    final List<String> sentLines = <String>[];
    for (final TrayItem item in tray.items) {
      if (!_sentThisVisit.contains(item.id)) {
        continue;
      }
      final String name = item.clientID == null
          ? 'The client'
          : (roster.forClient(item.clientID!)?.name ?? 'The client');
      sentLines.add('Sent. $name has the answer, and the book records it.');
    }
    final List<String> workedLines = _workedThisVisit.values.toList();
    if (drafts.isEmpty &&
        tickets.isEmpty &&
        sentLines.isEmpty &&
        workedLines.isEmpty) {
      return const <Widget>[];
    }
    final List<Widget> children = <Widget>[
      const SizedBox(height: 26),
      Semantics(
        header: true,
        child: Text(
          'Preparations',
          style: brandSerif(
            fontSize: 20,
            color: kBrandNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(
        banks.pick('assistantPrepFrame', seed: _seed, key: 'prep:frame'),
        style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
      ),
    ];
    // The focused draft first, then the rest in tray order.
    final List<TrayItem> orderedDrafts = <TrayItem>[
      for (final TrayItem item in drafts)
        if (item.id == widget.focusItemID) item,
      for (final TrayItem item in drafts)
        if (item.id != widget.focusItemID) item,
    ];
    for (final TrayItem item in orderedDrafts) {
      children.add(const SizedBox(height: 14));
      children.add(_draftCard(roster, banks, item));
    }
    for (final String line in sentLines) {
      children.add(const SizedBox(height: 12));
      children.add(
        Text(
          line,
          style: brandSerif(
            fontSize: 15,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
    for (final String line in workedLines) {
      children.add(const SizedBox(height: 12));
      children.add(
        Text(
          line,
          style: brandSerif(
            fontSize: 15,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
    for (final PreparedTicket ticket in tickets) {
      children.add(const SizedBox(height: 14));
      children.add(_ticketCard(roster, banks, ticket));
    }
    return children;
  }

  /// One drafted reply: the letter it answers, the draft whole,
  /// and its own Send — the real control, and the only one.
  Widget _draftCard(ClientRoster roster, LineBanks banks, TrayItem item) {
    final ClientPerson? person =
        item.clientID == null ? null : roster.forClient(item.clientID!);
    final String draft = banks.compose(
      'replyDraftBody',
      seed: _seed,
      key: '${item.id}:draft',
      slots: <String, String>{
        'address': person == null ? 'Sir or Madam' : formalAddressOf(person),
        'firm': _session.firmName,
      },
    );
    return _panel(
      children: <Widget>[
        _panelHeading('A Drafted Reply'),
        const SizedBox(height: 6),
        Text(
          'Answering the letter of '
          '${person?.name ?? 'a client'} — ${item.subject}, '
          'received ${formatFullDate(item.date)}.',
          style: brandSerif(fontSize: 14.5, color: kInkBrown, height: 1.45),
        ),
        const SizedBox(height: 10),
        for (final String paragraph in draft.split('\n\n'))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              paragraph,
              style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.55),
            ),
          ),
        const SizedBox(height: 4),
        Center(
          child: DeskPlaque(
            label: 'Send the Reply',
            width: 300,
            onPressed: () {
              unawaited(_sendReply(item));
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Or leave it standing. The letter waits until '
          '${formatFullDate(item.deadline!)}.',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 14, color: kInkBrown),
        ),
      ],
    );
  }

  /// The player's own act on the real control: the reply is
  /// sent, the complaint's answer records through the conduct
  /// law, and the whole state writes with the session.
  Future<void> _sendReply(TrayItem item) async {
    final ClientBookState? book = _session.clientBook;
    final MessageTrayState? tray = _session.messageTray;
    final ClientRoster? roster = _roster;
    if (book == null || tray == null || roster == null) {
      return;
    }
    final bool sent = answerTrayItem(
      tray: tray,
      book: book,
      roster: roster,
      item: item,
      choiceID: 'reply',
      today: _today,
    );
    if (sent) {
      _sentThisVisit.add(item.id);
      await _session.saveNow();
    }
    if (mounted) {
      setState(() {});
    }
  }

  /// One made-out ticket: its terms from the letter, her
  /// framing, and its own control — Work the Order, standing
  /// where the account can cover the order and the client's
  /// style gives the firm the word for it. Where it cannot be
  /// worked, the card says why in plain words, since an order
  /// the account cannot pay for is a wish, not an order.
  Widget _ticketCard(
    ClientRoster roster,
    LineBanks banks,
    PreparedTicket ticket,
  ) {
    final ClientBookState? book = _session.clientBook;
    final ClientPerson? person = roster.forClient(ticket.clientID);
    final ClientAccountState? account = book?.accountFor(ticket.clientID);
    final String companyName =
        _engine.pack.company(ticket.companyID)?.name ?? ticket.companyID;
    final String frame = banks.pick(
      'assistantTicketFrame',
      seed: _seed,
      key: '${ticket.id}:frame',
    );
    return _panel(
      children: <Widget>[
        _panelHeading('A Ticket Made Out'),
        const SizedBox(height: 6),
        Text(
          'Buy ${ticket.shares} shares of $companyName, for the '
          'account of ${person?.name ?? 'a client'}. Made out '
          '${formatFullDate(ticket.createdOn)} from the letter '
          'that asked for it.',
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.55),
        ),
        const SizedBox(height: 8),
        Text(
          frame,
          style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
        ),
        const SizedBox(height: 8),
        ..._ticketControl(ticket, person, account, companyName),
      ],
    );
  }

  /// The ticket's standing at its control: the figures and the
  /// Work the Order plaque where the order can be worked, or
  /// the plain statement of what bars it — the style's want of
  /// the client's word, the morning's want of a price, the
  /// account's shortfall.
  List<Widget> _ticketControl(
    PreparedTicket ticket,
    ClientPerson? person,
    ClientAccountState? account,
    String companyName,
  ) {
    Text statement(String text) {
      return Text(
        text,
        style: brandSerif(
          fontSize: 15.5,
          color: kInkBrown,
          fontWeight: FontWeight.w600,
          height: 1.5,
        ),
      );
    }

    if (account == null || person == null) {
      return <Widget>[
        statement(
          'The account does not stand in the book this morning, '
          'so the order cannot be worked.',
        ),
      ];
    }
    if (!ticketMayComplete(ticket: ticket, person: person)) {
      return <Widget>[
        statement(
          person.controlStyle == ClientControlStyle.mandate
              ? 'This ticket was made out by the house. '
                  '${person.name} holds a mandate account: the '
                  'firm trades only on the word of the client, '
                  'and no word of theirs stands behind this '
                  'ticket, so it cannot be worked.'
              : 'This ticket was made out by the house. '
                  '${person.name} holds an advisory account: the '
                  'firm prepares, and the client answers through '
                  'correspondence. No answer of theirs stands '
                  'behind this ticket, so it cannot be worked.',
        ),
      ];
    }
    final ClientTicketQuote? quote = quoteClientTicket(
      engine: _engine,
      ticket: ticket,
      house: _session.house,
    );
    if (quote == null) {
      return <Widget>[
        statement(
          'No price stands for $companyName this morning, so '
          'the order cannot be worked today. The ticket stands.',
        ),
      ];
    }
    if (account.cashCents <= 0) {
      return <Widget>[
        statement(
          'The account holds no funds placed yet, so the order '
          'cannot be worked. The ticket stands ready against '
          'the day it does.',
        ),
      ];
    }
    if (account.cashCents < quote.totalCostCents) {
      return <Widget>[
        statement(
          'The order comes to ${formatCents(quote.totalCostCents)} '
          'in all — ${formatCents(quote.tradeValueCents)} in '
          'shares and ${formatCents(quote.commissionCents)} in '
          'commission — and the account holds '
          '${formatCents(account.cashCents)}. The account cannot '
          'cover the order, so the ticket does not execute.',
        ),
      ];
    }
    return <Widget>[
      Text(
        'At this morning price of '
        '${formatPriceEighths(quote.pricePerShare)} a share: '
        '${formatCents(quote.tradeValueCents)} in shares and '
        '${formatCents(quote.commissionCents)} in commission, '
        '${formatCents(quote.totalCostCents)} in all, against '
        '${formatCents(account.cashCents)} in the account.',
        style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
      ),
      const SizedBox(height: 8),
      Text(
        'The commission is charged to the account and stands to '
        'the firm — the moment client money becomes firm money, '
        'at the working of an order.',
        style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
      ),
      const SizedBox(height: 10),
      Center(
        child: DeskPlaque(
          label: 'Work the Order',
          width: 300,
          onPressed: () {
            unawaited(_workTicket(ticket));
          },
        ),
      ),
    ];
  }

  /// The player's own act on the real control: the ticket is
  /// worked against the client's account through the engine,
  /// the commission lands in firm cash, and the whole state
  /// writes with the session.
  Future<void> _workTicket(PreparedTicket ticket) async {
    final ClientBookState? book = _session.clientBook;
    final MessageTrayState? tray = _session.messageTray;
    final ClientRoster? roster = _roster;
    if (book == null || tray == null || roster == null) {
      return;
    }
    final ClientTicketResult result = completePreparedTicket(
      engine: _engine,
      book: book,
      tray: tray,
      roster: roster,
      ticket: ticket,
      today: _today,
      house: _session.house,
    );
    if (result.completed) {
      final OrderFill fill = result.fill!;
      final String name =
          roster.forClient(ticket.clientID)?.name ?? 'The client';
      final String companyName =
          _engine.pack.company(ticket.companyID)?.name ?? ticket.companyID;
      _workedThisVisit[ticket.id] =
          'Worked. $name now holds ${ticket.shares} shares of '
          '$companyName, and the commission of '
          '${formatCents(fill.commissionCents)} stands to the firm.';
      await _session.saveNow();
    }
    if (mounted) {
      setState(() {});
    }
  }

  /// One panel of the conversation, in the client pages' dress:
  /// the slip paper and a brass frame.
  Widget _panel({required List<Widget> children}) {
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

  Widget _panelHeading(String text) {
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
}
