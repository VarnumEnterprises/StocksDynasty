// Stocks Dynasty — the message tray: one tray, three kinds of
// writing, and the letters' own pages.
//
// Decision 96 (Gregory, Dec 8, 2026): all three kinds stand in
// ONE tray — correspondence from named people, the firm's own
// memoranda, and letters of color — each kind in its own dress
// so the eye sorts them at a glance, and each kind NAMED in
// words on every row, because dress is never the only carrier.
// Items arrive dated with the steps and wait in the tray;
// reading never costs game time; an unread count is a count,
// in figures and words, never a color. The tray's Era 1 form
// follows the newspaper's doctrine (Decision 91): letters and
// telegrams in the broadsheet era's manner — the form is chosen
// by the in-game date at one point, so a later era's form slots
// into the same tray.
//
// Decisions ride in the correspondence: an item carrying one
// presents its answers as plaques, and answering records into
// the client systems through lib/tray_state.dart — the standing
// law, the instruction on the client's page, the ticket in the
// preparations. The complaint's answer is the one exception of
// route: it is completed at the assistant's desk, on the
// drafted reply's own Send (Decision 97), and this page names
// that route and opens it. Nothing on either page executes
// anything else.
//
// The state stands in lib/tray_state.dart; the words stand in
// the banks (lib/variation.dart). This file is the tray itself
// and the item's page, and the doors to them: the office, the
// client book, and the correspondence panel of a client's own
// page all open the tray from here.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'client_state.dart';
import 'clients.dart';
import 'conversation.dart';
import 'founding.dart' show kEraGreen;
import 'saves.dart';
import 'trading.dart' show formatFullDate;
import 'tray_state.dart';
import 'variation.dart';

/// The tray form the in-game date calls for (Decision 91's
/// pattern, the newspaper's own): the letters-and-memoranda
/// form of the print decades. Later eras return their own forms
/// from this one choice point.
enum TrayForm {
  /// Letters, telegrams, and house memoranda on paper.
  letters,
}

/// The form the tray takes on [date]. Every date the game can
/// currently reach stands in the letters era.
TrayForm trayFormForDate(GameDate date) {
  return TrayForm.letters;
}

/// Brings the session's tray and book forward to the engine's
/// standing morning, the way the client pages reconcile the
/// book: the turn observer runs the same reconciliation at
/// every turn, and a page that opens mid-visit reconciles again
/// so nothing it shows stands behind the date. A session
/// without a tray or a book reconciles nothing.
Future<void> reconcileSessionTray(FirmSession session) async {
  final MessageTrayState? tray = session.messageTray;
  final ClientBookState? book = session.clientBook;
  if (tray == null || book == null) {
    return;
  }
  final ClientRoster roster = await loadClientRoster();
  final LineBanks banks = await loadLineBanks();
  standRosterNames(roster);
  reconcileClientBook(book, roster, session.engine.clock.currentDate);
  reconcileTray(
    tray: tray,
    book: book,
    roster: roster,
    banks: banks,
    world: TrayWorld(
      firmSeed: session.engine.config.seed,
      firmName: session.firmName,
      firmCashCents: session.engine.firmPortfolio.cashCents,
      pack: session.engine.pack,
    ),
    today: session.engine.clock.currentDate,
  );
}

/// The dress of one kind: the paper tint and frame the tray's
/// rows and the item's page share, so a kind reads the same in
/// the list and on its own page. The kind's name in words
/// stands on every row beside the dress.
({Color paper, Color frame}) trayKindDress(TrayItemKind kind) {
  switch (kind) {
    case TrayItemKind.correspondence:
      return (paper: const Color(0xFFFBF5E3), frame: kBrassGold);
    case TrayItemKind.memorandum:
      return (paper: const Color(0xFFF4F1E6), frame: kBrandNavy);
    case TrayItemKind.color:
      return (paper: const Color(0xFFF7EBD8), frame: kEraGreen);
  }
}

/// The message tray itself: the three kinds in their sections,
/// newest first in each, the counts stated at the head.
class MessageTrayPage extends StatefulWidget {
  const MessageTrayPage({super.key, required this.session});

  final FirmSession session;

  @override
  State<MessageTrayPage> createState() => _MessageTrayPageState();
}

class _MessageTrayPageState extends State<MessageTrayPage> {
  FirmSession get _session => widget.session;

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
      await reconcileSessionTray(_session);
    } catch (_) {
      // The founding gate proved the files in this run; a load
      // that nevertheless fails leaves the tray standing as it
      // was, rather than inventing letters.
    }
    if (mounted) {
      setState(() {
        _ready = true;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'The Message Tray',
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
    final MessageTrayState? tray = _session.messageTray;
    if (!_ready || tray == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text(
          tray == null
              ? 'No tray stands with this firm yet.'
              : 'Sorting the tray…',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 17, color: kInkBrown),
        ),
      );
    }
    final int unread = tray.unreadCount;
    final int pending = tray.pendingDecisions.length;
    final List<Widget> children = <Widget>[
      Semantics(
        header: true,
        child: Text(
          'The Message Tray',
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 28,
            color: kBrandNavy,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        unread == 0
            ? 'Nothing in the tray stands unread.'
            : '$unread ${unread == 1 ? 'item stands' : 'items stand'} '
                  'unread${pending == 0 ? '.' : ', and $pending '
                  '${pending == 1 ? 'wants' : 'want'} your answer.'}',
        textAlign: TextAlign.center,
        style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.45),
      ),
    ];
    if (tray.items.isEmpty) {
      children.addAll(<Widget>[
        const SizedBox(height: 28),
        Text(
          'The tray stands empty. Letters arrive with the '
          'mornings, as the book writes and the house notes its '
          'business; what arrives will wait here, and reading '
          'never costs the firm a day.',
          textAlign: TextAlign.center,
          style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.55),
        ),
      ]);
    }
    for (final TrayItemKind kind in TrayItemKind.values) {
      final List<TrayItem> items = <TrayItem>[
        for (final TrayItem item in tray.items)
          if (item.kind == kind) item,
      ].reversed.toList();
      if (items.isEmpty) {
        continue;
      }
      children.add(const SizedBox(height: 26));
      children.add(_sectionHeading(kind));
      for (final TrayItem item in items) {
        children.add(const SizedBox(height: 12));
        children.add(_itemRow(item));
      }
    }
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

  Widget _sectionHeading(TrayItemKind kind) {
    final String title;
    switch (kind) {
      case TrayItemKind.correspondence:
        title = 'Correspondence';
      case TrayItemKind.memorandum:
        title = 'House Memoranda';
      case TrayItemKind.color:
        title = 'Letters of Color';
    }
    return Semantics(
      header: true,
      child: Text(
        title,
        style: brandSerif(
          fontSize: 20,
          color: kBrandNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// One row of the tray: the kind in words and its dress, the
  /// date and the sender, the subject, and the standing —
  /// unread, read, wanting an answer, answered, or passed —
  /// stated in words, with the unread also carrying the brass
  /// dot. The whole row is one door to the item's page.
  Widget _itemRow(TrayItem item) {
    final ({Color paper, Color frame}) dress = trayKindDress(item.kind);
    final String sender = item.clientID == null
        ? 'The House'
        : _senderName(item.clientID!);
    final String standing = item.standingWord;
    return Semantics(
      button: true,
      label:
          '${item.kind.label}. From $sender. ${item.subject}. '
          '${formatFullDate(item.date)}. $standing.',
      onTap: () {
        unawaited(_openItem(item));
      },
      child: ExcludeSemantics(
        child: InkWell(
          onTap: () {
            unawaited(_openItem(item));
          },
          child: Container(
            decoration: BoxDecoration(
              color: dress.paper,
              border: Border.all(color: dress.frame, width: 1.5),
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${item.kind.label} • ${formatFullDate(item.date)}',
                        style: brandSerif(
                          fontSize: 12.5,
                          color: kInkBrown.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    if (!item.read && !item.expired)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: kBrassGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.subject,
                  style: brandSerif(
                    fontSize: 18,
                    color: kInkBrown,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'From $sender • $standing',
                  style: brandSerif(fontSize: 14.5, color: kInkBrown),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _senderName(String clientID) {
    // The roster names the sender; the page loads it for the
    // rows the way the client pages do. Where the roster has
    // not landed yet in this visit, the id never prints: the
    // row waits for the load like every other page.
    return _rosterNameCache[clientID] ?? 'A Client of the Firm';
  }
}

/// The roster's names by id, kept for the tray's rows: the
/// pages load the roster on entry and stand the names here, so
/// a row never prints a raw id.
final Map<String, String> _rosterNameCache = <String, String>{};

/// Stands the roster's names in the tray's cache: called by the
/// pages that load the roster beside the tray (the tray page's
/// own load runs through [reconcileSessionTray], and the client
/// pages load the roster on their own account).
void standRosterNames(ClientRoster roster) {
  for (final ClientPerson person in roster.people) {
    _rosterNameCache[person.id] = person.name;
  }
}

/// One item's own page: the letter whole, in its kind's dress,
/// and the decision it carries — its answers as plaques, or the
/// route to the drafted reply where the letter is a complaint.
class TrayItemPage extends StatefulWidget {
  const TrayItemPage({super.key, required this.session, required this.itemID});

  final FirmSession session;
  final String itemID;

  @override
  State<TrayItemPage> createState() => _TrayItemPageState();
}

class _TrayItemPageState extends State<TrayItemPage> {
  FirmSession get _session => widget.session;
  GameDate get _today => _session.engine.clock.currentDate;

  @override
  void initState() {
    super.initState();
    // Opening the item reads it: the mark lands at once and is
    // written with the session's next save, which this page
    // calls for directly — a read is a small act, and the tray
    // should never lose it.
    final TrayItem? item = _session.messageTray?.itemFor(widget.itemID);
    if (item != null && !item.read) {
      item.read = true;
      unawaited(_session.saveNow());
    }
  }

  TrayItem? get _item => _session.messageTray?.itemFor(widget.itemID);

  Future<void> _answer(TrayItem item, String choiceID) async {
    final ClientBookState? book = _session.clientBook;
    final MessageTrayState? tray = _session.messageTray;
    if (book == null || tray == null) {
      return;
    }
    final ClientRoster roster = await loadClientRoster();
    final bool answered = answerTrayItem(
      tray: tray,
      book: book,
      roster: roster,
      item: item,
      choiceID: choiceID,
      today: _today,
    );
    if (answered) {
      await _session.saveNow();
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _reviewDraft(TrayItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) {
          return AssistantConversationPage(
            session: _session,
            focusItemID: item.id,
          );
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final TrayItem? item = _item;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          item?.kind.label ?? 'The Message Tray',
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
                child: item == null ? _missing() : _letter(item),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _missing() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Text(
        'That item no longer stands in the tray.',
        textAlign: TextAlign.center,
        style: brandSerif(fontSize: 17, color: kInkBrown),
      ),
    );
  }

  Widget _letter(TrayItem item) {
    final ({Color paper, Color frame}) dress = trayKindDress(item.kind);
    final String sender = item.clientID == null
        ? 'The House'
        : (_rosterNameCache[item.clientID!] ?? 'A Client of the Firm');
    final List<Widget> children = <Widget>[
      Container(
        decoration: BoxDecoration(
          color: dress.paper,
          border: Border.all(color: dress.frame, width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${item.kind.label} • ${formatFullDate(item.date)}',
              style: brandSerif(
                fontSize: 12.5,
                color: kInkBrown.withValues(alpha: 0.7),
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              header: true,
              child: Text(
                item.subject,
                style: brandSerif(
                  fontSize: 23,
                  color: kBrandNavy,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'From $sender',
              style: brandSerif(
                fontSize: 15,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            for (final String paragraph in item.body.split('\n\n'))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  paragraph,
                  style: brandSerif(
                    fontSize: 16.5,
                    color: kInkBrown,
                    height: 1.55,
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
    children.addAll(_decisionSection(item));
    children.addAll(<Widget>[
      const SizedBox(height: 24),
      Center(
        child: DeskPlaque(
          label: 'Back to the Tray',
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

  /// The decision the letter carries, in its standing: the
  /// answers as plaques while it stands open (with its patience
  /// named), the route to the draft where the letter is a
  /// complaint, and the record of the answer once it is given.
  List<Widget> _decisionSection(TrayItem item) {
    final TrayDecisionKind? kind = item.decisionKind;
    if (kind == null) {
      return const <Widget>[];
    }
    final List<Widget> children = <Widget>[const SizedBox(height: 20)];
    if (item.expired) {
      children.add(
        Text(
          'The moment for an answer has passed. The letter '
          'stands in the tray, and the standing of the client '
          'has felt the silence, as the book records.',
          style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
        ),
      );
      return children;
    }
    if (item.answeredChoice != null) {
      children.add(
        Text(
          'Answered on ${formatFullDate(item.answeredOn!)} — '
          '${_answerLabel(item)}.',
          style: brandSerif(
            fontSize: 15.5,
            color: kInkBrown,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
      );
      return children;
    }
    children.add(
      Text(
        'This letter wants your answer by '
        '${formatFullDate(item.deadline!)}.',
        style: brandSerif(
          fontSize: 15.5,
          color: kInkBrown,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    children.add(const SizedBox(height: 12));
    if (kind == TrayDecisionKind.complaint) {
      children.add(
        Text(
          'Your assistant has drafted a reply. It stands with '
          'her, awaiting your review; nothing is sent until your '
          'own hand sends it.',
          style: brandSerif(fontSize: 15.5, color: kInkBrown, height: 1.5),
        ),
      );
      children.add(const SizedBox(height: 12));
      children.add(
        Center(
          child: DeskPlaque(
            label: 'Review the Drafted Reply',
            width: 320,
            onPressed: () {
              unawaited(_reviewDraft(item));
            },
          ),
        ),
      );
      return children;
    }
    for (final TrayDecisionOption option in trayDecisionOptions(kind)) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Center(
            child: DeskPlaque(
              label: option.label,
              width: 320,
              onPressed: () {
                unawaited(_answer(item, option.id));
              },
            ),
          ),
        ),
      );
    }
    return children;
  }

  /// The answer's words, for the record line: the option's own
  /// label, or the sending of the draft where the answer was a
  /// reply.
  String _answerLabel(TrayItem item) {
    if (item.answeredChoice == 'reply') {
      return 'The Drafted Reply Was Sent';
    }
    for (final TrayDecisionOption option
        in trayDecisionOptions(item.decisionKind!)) {
      if (option.id == item.answeredChoice) {
        return option.label;
      }
    }
    return 'Answered';
  }
}

/// A small standing line for a door to the tray: the unread
/// count in words, for the office and the client book to stand
/// beneath their plaques. A count is a count — figures and
/// words, never a color.
String trayUnreadLine(MessageTrayState? tray) {
  if (tray == null) {
    return '';
  }
  final int unread = tray.unreadCount;
  if (unread == 0) {
    return 'The tray stands read.';
  }
  return '$unread unread in the tray.';
}
