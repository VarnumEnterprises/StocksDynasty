// Stocks Dynasty — the message tray's state: one firm's tray
// of letters, memoranda, and preparations, held in the app
// layer under the save store's discipline.
//
// Decision 96 (Gregory, Dec 8, 2026): the firm's messages stand
// in ONE tray of three kinds — CORRESPONDENCE from named people,
// some of it carrying decisions for the player; the firm's own
// MEMORANDA, house business in era form; and LETTERS OF COLOR
// from the book's people, no decisions attached, the human
// weather of the firm and the natural home of a client's
// warming or cooling tone (Decision 94). Decision 97: the
// assistant's preparations — a drafted reply, a made-out ticket
// — stand in the tray's keeping until the player's own hand
// completes them; she executes nothing, and neither does this
// state.
//
// The tray's items are MADE, not authored one by one: the
// variation engine (lib/variation.dart, Decision 89) composes
// each letter from the written banks at the morning it falls
// due, the text is stored in the item as it was made, and the
// schedule that made it — each client's next letter mornings —
// stands in the state beside the items, so a restored firm
// finds its tray exactly as it was left and no letter is ever
// made twice or made early. A letter knows only its own
// morning: generation reads the book and the pack as of the
// date it runs, and a letter of color carries no market fact
// at all, by the banks' own discipline.
//
// The tray persists the way the client book persists (the
// clients build, lib/client_state.dart): one file per firm in
// its own folder of the saves folder, in the save's canonical
// encoding, written inside the session's one serialized save
// chain immediately after the client book — firm, book, and
// tray land together or fail together. The conduct the tray
// drives is Decision 94's law, implemented in the client state;
// this file calls it, tempered per client, and records what it
// did in the client's own history, where the relationship's
// record stands.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'client_state.dart';
import 'clients.dart';
import 'founding.dart' show formatCents, formatMonthYear;
import 'variation.dart';

/// The history line for a complaint answered in writing.
const String kTrayReplySentLine = 'The firm answered the complaint in writing.';

/// The history line for an accepted instruction change.
const String kTrayAcceptedInstructionLine =
    'The firm accepted the new standing instruction.';

/// The history line for a declined instruction change.
const String kTrayDeclinedInstructionLine =
    'The firm kept the standing instruction as it stood, and '
    'wrote to say so.';

/// The history line for a meeting taken.
const String kTrayMeetingTakenLine = 'The firm met with the client, as asked.';

/// The history line for a meeting declined.
const String kTrayMeetingDeclinedLine =
    'The firm declined the meeting with thanks, in writing.';

/// The history line for an order whose ticket was prepared.
const String kTrayOrderPreparedLine =
    'The firm made out the ticket for the order the client '
    'asked for.';

/// The history line for an order declined.
const String kTrayOrderDeclinedLine = 'The firm declined the order, in writing.';

/// The history line for a letter that went unanswered past its
/// patience: Decision 94's neglect, in the record's plain words.
const String kTrayUnansweredLine = 'A letter went unanswered past its patience.';

/// The days a decision letter waits for its answer, by the
/// client's temperament (Decision 94): a slow client's letter
/// waits six weeks, an even one four, a quick one a fortnight.
/// Draft tuning in the balance research's standing — the
/// patience is read in days so a monthly step and a weekly step
/// both meet the same letter on the same morning.
int trayPatienceDays(ClientTemperament temperament) {
  switch (temperament) {
    case ClientTemperament.slow:
      return 42;
    case ClientTemperament.measured:
      return 28;
    case ClientTemperament.quick:
      return 14;
  }
}

/// The formal address of a client, in the era's letter form:
/// Mr. Ruff, Miss Bowtie. The surname is the name's last word;
/// the title follows the record's pronoun.
String formalAddressOf(ClientPerson person) {
  final List<String> parts = person.name.split(' ');
  final String surname = parts.isEmpty ? person.name : parts.last;
  return '${person.pronoun == 'she' ? 'Miss' : 'Mr.'} $surname';
}

/// The three kinds of the one tray (Decision 96). Each kind
/// keeps its own dress on the tray page, so the eye sorts them
/// at a glance; the kind is also named in words on every item,
/// because dress is never the only carrier.
enum TrayItemKind {
  correspondence('correspondence', 'Correspondence'),
  memorandum('memorandum', 'House Memorandum'),
  color('color', 'A Letter of Color');

  const TrayItemKind(this.storageName, this.label);

  final String storageName;
  final String label;

  static TrayItemKind fromStorageName(String name) {
    for (final TrayItemKind value in TrayItemKind.values) {
      if (value.storageName == name) {
        return value;
      }
    }
    throw FormatException('Unknown tray item kind: $name');
  }
}

/// The decisions a correspondence item can carry (Decision 96):
/// the four asks a client's letter makes of the player in this
/// build. An item with no decision is a letter to read, not to
/// answer.
enum TrayDecisionKind {
  changedInstruction('changedInstruction'),
  complaint('complaint'),
  meeting('meeting'),
  orderInstruction('orderInstruction');

  const TrayDecisionKind(this.storageName);

  final String storageName;

  static TrayDecisionKind fromStorageName(String name) {
    for (final TrayDecisionKind value in TrayDecisionKind.values) {
      if (value.storageName == name) {
        return value;
      }
    }
    throw FormatException('Unknown tray decision kind: $name');
  }
}

/// One answer a decision offers, by its stable id: the tray
/// page prints the labels, and the state records the id chosen.
class TrayDecisionOption {
  const TrayDecisionOption(this.id, this.label);

  final String id;
  final String label;
}

/// The answers each decision kind offers. The complaint's one
/// answer is the drafted reply, and it is not given here: it is
/// completed at the assistant's desk, on the draft's own Send
/// (Decision 97) — the tray item names the route, and
/// [answerTrayItem] records the sending under the id 'reply'.
List<TrayDecisionOption> trayDecisionOptions(TrayDecisionKind kind) {
  switch (kind) {
    case TrayDecisionKind.changedInstruction:
      return const <TrayDecisionOption>[
        TrayDecisionOption('accept', 'Accept the New Instruction'),
        TrayDecisionOption('decline', 'Keep the Present Instruction'),
      ];
    case TrayDecisionKind.complaint:
      return const <TrayDecisionOption>[];
    case TrayDecisionKind.meeting:
      return const <TrayDecisionOption>[
        TrayDecisionOption('take', 'Take the Meeting'),
        TrayDecisionOption('decline', 'Decline With Thanks'),
      ];
    case TrayDecisionKind.orderInstruction:
      return const <TrayDecisionOption>[
        TrayDecisionOption('prepare', 'Prepare the Ticket'),
        TrayDecisionOption('decline', 'Decline the Order'),
      ];
  }
}

/// One item of the tray: a letter, a memorandum, or a letter of
/// color, with the text as it was made on its morning and the
/// record of what the player did with it.
class TrayItem {
  TrayItem({
    required this.id,
    required this.kind,
    required this.date,
    required this.subject,
    required this.body,
    this.clientID,
    this.read = false,
    this.decisionKind,
    this.deadline,
    this.instructionText,
    this.orderCompanyID,
    this.orderShares,
    this.answeredChoice,
    this.answeredOn,
    this.expired = false,
  });

  /// The item's stable id, unique in the firm's tray: the
  /// generation schedule mints it from the client and the count
  /// of that client's letters, or from the memorandum's event.
  final String id;

  /// Which of the tray's three kinds this item is.
  final TrayItemKind kind;

  /// The morning the item belongs to: the day its letter was
  /// written, or its event fell. Never a morning after the one
  /// it was made on — a letter knows only its own morning.
  final GameDate date;

  /// The sender for correspondence and color: a roster client
  /// id. Memoranda carry the client they concern, where they
  /// concern one.
  final String? clientID;

  /// The item's subject line, in Title Case, as the banks made
  /// it or the event named it.
  final String subject;

  /// The item's whole text, as made. A letter's text never
  /// changes after its morning; the record of the answer stands
  /// in the fields below, not in the letter.
  final String body;

  /// Whether the player has opened the item.
  bool read;

  /// The decision the item carries, where it carries one.
  final TrayDecisionKind? decisionKind;

  /// The morning the decision's patience runs out, where the
  /// item carries a decision: unanswered past this date, the
  /// letter draws Decision 94's neglect, once.
  final GameDate? deadline;

  /// For a changed instruction: the proposed new instruction,
  /// in the letter's own words — the text that stands on the
  /// client's page when the firm accepts it.
  final String? instructionText;

  /// For an order instruction: the company the letter names, by
  /// pack id, and the shares it asks for. The terms are the
  /// letter's, drawn from the pack as it stood on the letter's
  /// morning.
  final String? orderCompanyID;
  final int? orderShares;

  /// The answer the player gave, by its option id ('reply' for
  /// a complaint answered by its drafted reply), and the
  /// morning it was given. Null while the decision stands open.
  String? answeredChoice;
  GameDate? answeredOn;

  /// Whether the decision's moment passed unanswered. An
  /// expired item keeps its letter; only its answer is gone.
  bool expired;

  /// Whether the item still wants the player's answer.
  bool get wantsAnswer =>
      decisionKind != null && answeredChoice == null && !expired;

  /// The item's standing in words, for the tray's rows and the
  /// assistant's reading: an open decision outranks a mere
  /// unread, and an answered or passed item says so plainly.
  String get standingWord {
    if (expired) {
      return 'The Moment Passed';
    }
    if (answeredChoice != null) {
      return 'Answered';
    }
    if (wantsAnswer) {
      return 'Wants Your Answer';
    }
    return read ? 'Read' : 'Unread';
  }

  factory TrayItem.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'TrayItem');
    return TrayItem(
      id: asString(map['id'], 'id'),
      kind: TrayItemKind.fromStorageName(asString(map['kind'], 'kind')),
      date: GameDate.fromJson(map['date']),
      subject: asString(map['subject'], 'subject'),
      body: asString(map['body'], 'body'),
      clientID: map['clientID'] is String ? map['clientID'] as String : null,
      read: map['read'] == true,
      decisionKind: map['decisionKind'] is String
          ? TrayDecisionKind.fromStorageName(
              map['decisionKind'] as String,
            )
          : null,
      deadline: map['deadline'] == null
          ? null
          : GameDate.fromJson(map['deadline']),
      instructionText: map['instructionText'] is String
          ? map['instructionText'] as String
          : null,
      orderCompanyID: map['orderCompanyID'] is String
          ? map['orderCompanyID'] as String
          : null,
      orderShares: map['orderShares'] is int ? map['orderShares'] as int : null,
      answeredChoice: map['answeredChoice'] is String
          ? map['answeredChoice'] as String
          : null,
      answeredOn: map['answeredOn'] == null
          ? null
          : GameDate.fromJson(map['answeredOn']),
      expired: map['expired'] == true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'answeredChoice': answeredChoice,
        'answeredOn': answeredOn?.toJson(),
        'body': body,
        'clientID': clientID,
        'date': date.toJson(),
        'deadline': deadline?.toJson(),
        'decisionKind': decisionKind?.storageName,
        'expired': expired,
        'id': id,
        'instructionText': instructionText,
        'kind': kind.storageName,
        'orderCompanyID': orderCompanyID,
        'orderShares': orderShares,
        'read': read,
        'subject': subject,
      };

  @override
  bool operator ==(Object other) =>
      other is TrayItem &&
      other.id == id &&
      other.kind == kind &&
      other.date == date &&
      other.clientID == clientID &&
      other.subject == subject &&
      other.body == body &&
      other.read == read &&
      other.decisionKind == decisionKind &&
      other.deadline == deadline &&
      other.instructionText == instructionText &&
      other.orderCompanyID == orderCompanyID &&
      other.orderShares == orderShares &&
      other.answeredChoice == answeredChoice &&
      other.answeredOn == answeredOn &&
      other.expired == expired;

  @override
  int get hashCode => Object.hash(
        id,
        kind,
        date,
        clientID,
        subject,
        body,
        read,
        decisionKind,
        deadline,
        instructionText,
        orderCompanyID,
        orderShares,
        answeredChoice,
        answeredOn,
        expired,
      );
}

/// Where a prepared ticket's word comes from (Decision 20):
/// the client's own instruction, in their letter — or the
/// house's preparation, made out on the firm's judgment where
/// the client's style allows the firm to prepare at all. The
/// origin governs whether the ticket may be completed at its
/// control (lib/client_trading.dart): a ticket on the client's
/// word may be worked for any style; a house ticket may be
/// worked only for a discretionary account, whose client has
/// given the firm its judgment to trade on.
enum TicketOrigin {
  instruction('instruction'),
  house('house');

  const TicketOrigin(this.storageName);

  final String storageName;

  static TicketOrigin fromStorageName(String name) {
    for (final TicketOrigin value in TicketOrigin.values) {
      if (value.storageName == name) {
        return value;
      }
    }
    throw FormatException('Unknown ticket origin: $name');
  }
}

/// One ticket the assistant has made out (Decision 97): the
/// terms of a client's order, prepared from the letter that
/// asked for it, standing unfilled until the player's own hand
/// completes it at the ticket itself (the client trading build,
/// lib/client_trading.dart). The preparation itself moves
/// nothing — no cash, no shares, no standing beyond the
/// letter's answer — and this record is the whole of what
/// preparing makes.
class PreparedTicket {
  const PreparedTicket({
    required this.id,
    required this.clientID,
    required this.companyID,
    required this.shares,
    required this.createdOn,
    required this.sourceItemID,
    this.origin = TicketOrigin.instruction,
  });

  /// The preparation's stable id, minted from its letter's.
  final String id;

  /// The client whose order it is.
  final String clientID;

  /// The company the letter named, by pack id.
  final String companyID;

  /// The shares the letter asked for.
  final int shares;

  /// The morning the ticket was made out.
  final GameDate createdOn;

  /// The correspondence item the ticket was prepared from.
  final String sourceItemID;

  /// Where the ticket's word comes from (Decision 20). A tray
  /// written before this field existed reads it as the client's
  /// instruction — every ticket the tray has ever made out was
  /// made from a client's letter, so the reading is the record.
  final TicketOrigin origin;

  factory PreparedTicket.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'PreparedTicket');
    return PreparedTicket(
      id: asString(map['id'], 'id'),
      clientID: asString(map['clientID'], 'clientID'),
      companyID: asString(map['companyID'], 'companyID'),
      shares: asInt(map['shares'], 'shares'),
      createdOn: GameDate.fromJson(map['createdOn']),
      sourceItemID: asString(map['sourceItemID'], 'sourceItemID'),
      origin: map['origin'] is String
          ? TicketOrigin.fromStorageName(map['origin'] as String)
          : TicketOrigin.instruction,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'clientID': clientID,
        'companyID': companyID,
        'createdOn': createdOn.toJson(),
        'id': id,
        'origin': origin.storageName,
        'shares': shares,
        'sourceItemID': sourceItemID,
      };

  @override
  bool operator ==(Object other) =>
      other is PreparedTicket &&
      other.id == id &&
      other.clientID == clientID &&
      other.companyID == companyID &&
      other.shares == shares &&
      other.createdOn == createdOn &&
      other.sourceItemID == sourceItemID &&
      other.origin == origin;

  @override
  int get hashCode => Object.hash(
      id, clientID, companyID, shares, createdOn, sourceItemID, origin);
}

bool _trayListEquals<T>(List<T> a, List<T> b) {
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

bool _trayMapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (a.length != b.length) {
    return false;
  }
  for (final MapEntry<K, V> entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

/// One firm's whole tray: the items standing in it, the
/// preparations awaiting the player's hand, and the schedule
/// and notes the generation reads — each client's letter
/// counts and next mornings, the standing word last noted for
/// each client (the memorandum on a crossing is made once, when
/// the word first stands changed), and the month the last house
/// memorandum was made for.
class MessageTrayState {
  MessageTrayState({
    required this.openedOn,
    List<TrayItem>? items,
    List<PreparedTicket>? preparations,
    Map<String, int>? correspondenceCounts,
    Map<String, int>? colorCounts,
    Map<String, GameDate>? nextCorrespondence,
    Map<String, GameDate>? nextColor,
    Map<String, String>? lastNotedStandingWord,
    required this.lastMonthlyMemoKey,
  })  : items = items ?? <TrayItem>[],
        preparations = preparations ?? <PreparedTicket>[],
        correspondenceCounts = correspondenceCounts ?? <String, int>{},
        colorCounts = colorCounts ?? <String, int>{},
        nextCorrespondence = nextCorrespondence ?? <String, GameDate>{},
        nextColor = nextColor ?? <String, GameDate>{},
        lastNotedStandingWord =
            lastNotedStandingWord ?? <String, String>{};

  /// The morning the tray opened: the founding morning, or the
  /// standing morning of a firm whose save predates the tray.
  /// Nothing in the tray is dated before it — a tray seated
  /// late invents no history behind itself.
  final GameDate openedOn;

  /// Every item the tray holds, in the order the mornings made
  /// them.
  final List<TrayItem> items;

  /// The tickets the assistant has made out, in the order she
  /// made them.
  final List<PreparedTicket> preparations;

  /// How many correspondence items each client has sent, by
  /// roster id: the count the next letter's id and place in the
  /// rotation are minted from.
  final Map<String, int> correspondenceCounts;

  /// How many letters of color each client has sent.
  final Map<String, int> colorCounts;

  /// The next morning each client writes correspondence, by
  /// roster id. A client with no entry has not been scheduled
  /// yet; the schedule seats on first sight of the client.
  final Map<String, GameDate> nextCorrespondence;

  /// The next morning each client writes a letter of color.
  final Map<String, GameDate> nextColor;

  /// The standing word last noted for each client: the
  /// memorandum on a crossing is made when the word first
  /// differs from this, and this then takes the new word.
  final Map<String, String> lastNotedStandingWord;

  /// The month key (year and month) the last monthly house
  /// memorandum was made for.
  String lastMonthlyMemoKey;

  /// The item standing against one id, or null.
  TrayItem? itemFor(String id) {
    for (final TrayItem item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  /// The items of one client, newest last: the correspondence
  /// section of the client's own page reads these.
  List<TrayItem> itemsForClient(String clientID) {
    return <TrayItem>[
      for (final TrayItem item in items)
        if (item.clientID == clientID) item,
    ];
  }

  /// The items standing unread: the tray's count, stated in
  /// words and figures wherever it stands, never in color.
  int get unreadCount =>
      items.where((TrayItem item) => !item.read && !item.expired).length;

  /// The items whose decisions still want the player's answer.
  List<TrayItem> get pendingDecisions {
    return <TrayItem>[
      for (final TrayItem item in items)
        if (item.wantsAnswer) item,
    ];
  }

  /// The drafted replies standing prepared: one for every
  /// complaint still wanting its answer. A draft is not stored
  /// — it is drawn from its letter whenever it is read, by the
  /// same seeded choice that made the letter, so the draft the
  /// player reviews is the draft that stands until it is sent.
  List<TrayItem> get openComplaints {
    return <TrayItem>[
      for (final TrayItem item in items)
        if (item.decisionKind == TrayDecisionKind.complaint &&
            item.wantsAnswer)
          item,
    ];
  }

  factory MessageTrayState.fromJson(Object? json) {
    final Map<String, Object?> map = asObject(json, 'MessageTrayState');
    Map<String, int> intMap(String field) {
      final Object? raw = map[field];
      if (raw is! Map<String, Object?>) {
        return <String, int>{};
      }
      return <String, int>{
        for (final MapEntry<String, Object?> entry in raw.entries)
          entry.key: asInt(entry.value, field),
      };
    }

    Map<String, GameDate> dateMap(String field) {
      final Object? raw = map[field];
      if (raw is! Map<String, Object?>) {
        return <String, GameDate>{};
      }
      return <String, GameDate>{
        for (final MapEntry<String, Object?> entry in raw.entries)
          entry.key: GameDate.fromJson(entry.value),
      };
    }

    Map<String, String> stringMap(String field) {
      final Object? raw = map[field];
      if (raw is! Map<String, Object?>) {
        return <String, String>{};
      }
      return <String, String>{
        for (final MapEntry<String, Object?> entry in raw.entries)
          entry.key: asString(entry.value, field),
      };
    }

    return MessageTrayState(
      openedOn: GameDate.fromJson(map['openedOn']),
      items: <TrayItem>[
        for (final Object? entry in asArray(map['items'], 'items'))
          TrayItem.fromJson(entry),
      ],
      preparations: <PreparedTicket>[
        for (final Object? entry in asArray(map['preparations'], 'preparations'))
          PreparedTicket.fromJson(entry),
      ],
      correspondenceCounts: intMap('correspondenceCounts'),
      colorCounts: intMap('colorCounts'),
      nextCorrespondence: dateMap('nextCorrespondence'),
      nextColor: dateMap('nextColor'),
      lastNotedStandingWord: stringMap('lastNotedStandingWord'),
      lastMonthlyMemoKey: asString(
        map['lastMonthlyMemoKey'],
        'lastMonthlyMemoKey',
      ),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'colorCounts': <String, Object?>{
          for (final MapEntry<String, int> entry in colorCounts.entries)
            entry.key: entry.value,
        },
        'correspondenceCounts': <String, Object?>{
          for (final MapEntry<String, int> entry
              in correspondenceCounts.entries)
            entry.key: entry.value,
        },
        'items': <Object?>[
          for (final TrayItem item in items) item.toJson(),
        ],
        'lastMonthlyMemoKey': lastMonthlyMemoKey,
        'lastNotedStandingWord': <String, Object?>{
          for (final MapEntry<String, String> entry
              in lastNotedStandingWord.entries)
            entry.key: entry.value,
        },
        'nextColor': <String, Object?>{
          for (final MapEntry<String, GameDate> entry in nextColor.entries)
            entry.key: entry.value.toJson(),
        },
        'nextCorrespondence': <String, Object?>{
          for (final MapEntry<String, GameDate> entry
              in nextCorrespondence.entries)
            entry.key: entry.value.toJson(),
        },
        'openedOn': openedOn.toJson(),
        'preparations': <Object?>[
          for (final PreparedTicket ticket in preparations) ticket.toJson(),
        ],
      };

  /// The canonical byte form of this tray: the encoding the
  /// store writes, identical for identical trays.
  String encodeCanonical() => canonicalJsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is MessageTrayState &&
      other.openedOn == openedOn &&
      other.lastMonthlyMemoKey == lastMonthlyMemoKey &&
      _trayListEquals(other.items, items) &&
      _trayListEquals(other.preparations, preparations) &&
      _trayMapEquals(other.correspondenceCounts, correspondenceCounts) &&
      _trayMapEquals(other.colorCounts, colorCounts) &&
      _trayMapEquals(other.nextCorrespondence, nextCorrespondence) &&
      _trayMapEquals(other.nextColor, nextColor) &&
      _trayMapEquals(other.lastNotedStandingWord, lastNotedStandingWord);

  @override
  int get hashCode => Object.hash(
        openedOn,
        lastMonthlyMemoKey,
        Object.hashAll(items),
        Object.hashAll(preparations),
        Object.hashAll(
          correspondenceCounts.entries.map(
            (MapEntry<String, int> e) => Object.hash(e.key, e.value),
          ),
        ),
        Object.hashAll(
          colorCounts.entries.map(
            (MapEntry<String, int> e) => Object.hash(e.key, e.value),
          ),
        ),
        Object.hashAll(
          nextCorrespondence.entries.map(
            (MapEntry<String, GameDate> e) => Object.hash(e.key, e.value),
          ),
        ),
        Object.hashAll(
          nextColor.entries.map(
            (MapEntry<String, GameDate> e) => Object.hash(e.key, e.value),
          ),
        ),
        Object.hashAll(
          lastNotedStandingWord.entries.map(
            (MapEntry<String, String> e) => Object.hash(e.key, e.value),
          ),
        ),
      );
}

/// The month key the monthly memorandum is seated against:
/// the year and the month, as one string.
String trayMonthKey(GameDate date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

/// Seats a new firm's tray: empty, its monthly memorandum
/// seated against the opening month, and nothing in it dated
/// before the opening morning — the first letters fall due in
/// the days after the book opens, as the schedule seats them.
MessageTrayState seedMessageTray({required GameDate openedOn}) {
  return MessageTrayState(
    openedOn: openedOn,
    lastMonthlyMemoKey: trayMonthKey(openedOn),
  );
}

/// The facts of the world the tray's making reads, bundled:
/// the firm's seed (the variation engine's seed — one firm
/// speaks one way, another firm another), its name (the letters
/// address it and thank it), its cash (the monthly memorandum
/// states it, apart from the clients' money), and the pack (an
/// order letter names a company the pack prices on its own
/// morning, and no other).
class TrayWorld {
  const TrayWorld({
    required this.firmSeed,
    required this.firmName,
    required this.firmCashCents,
    required this.pack,
  });

  final int firmSeed;
  final String firmName;
  final int firmCashCents;
  final MarketDataPack pack;
}

/// Records one conduct movement in a client's history where it
/// crossed a standing word: the law moved the figure in the
/// state; where the WORD changed, the relationship's record
/// says so, dated the morning it happened. [before] is the word
/// [ClientAccountState.applyConduct] returned from before the
/// movement.
void _noteCrossing(
  ClientAccountState account,
  ClientPerson person,
  String before,
  GameDate date,
) {
  final String after = clientStandingWord(account.standing);
  if (after == before) {
    return;
  }
  int rank(String word) => word == 'High' ? 2 : (word == 'Steady' ? 1 : 0);
  final bool rose = rank(after) > rank(before);
  account.history.add(
    ClientHistoryEntry(
      date: date,
      text:
          '${person.possessiveHeading} standing with the firm '
          '${rose ? 'rose' : 'fell'} to $after.',
    ),
  );
}

/// Answers one decision item, in the state's own keeping: the
/// conduct the answer calls for lands through Decision 94's
/// law, tempered by the client's temperament; the effects the
/// answer rules land in the client systems (an accepted
/// instruction stands on the account; a prepared order stands
/// in the tray's preparations); and the relationship's record
/// takes its dated line. Returns false where the item carries
/// no open decision or the choice is not among its answers —
/// the caller asked for something the letter does not offer.
///
/// The complaint's answer comes here under the choice id
/// 'reply', from the drafted reply's own Send in the
/// conversation (Decision 97): the sending is the player's act
/// on the real control, and this is only its record.
bool answerTrayItem({
  required MessageTrayState tray,
  required ClientBookState book,
  required ClientRoster roster,
  required TrayItem item,
  required String choiceID,
  required GameDate today,
}) {
  final TrayDecisionKind? kind = item.decisionKind;
  if (kind == null || !item.wantsAnswer) {
    return false;
  }
  final ClientPerson? person =
      item.clientID == null ? null : roster.forClient(item.clientID!);
  final ClientAccountState? account =
      item.clientID == null ? null : book.accountFor(item.clientID!);
  if (person == null || account == null || account.isClosed) {
    return false;
  }
  void conduct(ClientConduct driver, String line) {
    final String before = account.applyConduct(driver, person.temperament);
    account.history.add(ClientHistoryEntry(date: today, text: line));
    _noteCrossing(account, person, before, today);
  }

  switch (kind) {
    case TrayDecisionKind.changedInstruction:
      if (choiceID == 'accept') {
        conduct(ClientConduct.attention, kTrayAcceptedInstructionLine);
        _applySecondDriver(
          account,
          person,
          ClientConduct.execution,
          today,
        );
        account.instructionOverride = item.instructionText;
      } else if (choiceID == 'decline') {
        conduct(ClientConduct.attention, kTrayDeclinedInstructionLine);
      } else {
        return false;
      }
    case TrayDecisionKind.complaint:
      if (choiceID != 'reply') {
        return false;
      }
      conduct(ClientConduct.attention, kTrayReplySentLine);
    case TrayDecisionKind.meeting:
      if (choiceID == 'take') {
        conduct(ClientConduct.attention, kTrayMeetingTakenLine);
        _applySecondDriver(
          account,
          person,
          ClientConduct.execution,
          today,
        );
      } else if (choiceID == 'decline') {
        conduct(ClientConduct.attention, kTrayMeetingDeclinedLine);
      } else {
        return false;
      }
    case TrayDecisionKind.orderInstruction:
      if (choiceID == 'prepare') {
        conduct(ClientConduct.attention, kTrayOrderPreparedLine);
        tray.preparations.add(
          PreparedTicket(
            id: 'ticket-${item.id}',
            clientID: item.clientID!,
            companyID: item.orderCompanyID!,
            shares: item.orderShares!,
            createdOn: today,
            sourceItemID: item.id,
            origin: TicketOrigin.instruction,
          ),
        );
      } else if (choiceID == 'decline') {
        conduct(ClientConduct.attention, kTrayOrderDeclinedLine);
      } else {
        return false;
      }
  }
  item.answeredChoice = choiceID;
  item.answeredOn = today;
  item.read = true;
  return true;
}

/// Applies one conduct movement for the client desk outside
/// the tray's answers — the working of an order, the settling
/// of an urged position (lib/client_trading.dart) — through the
/// same law and the same record as an answer here: the
/// movement lands tempered, its dated line stands in the
/// account's history, and a crossing of a standing word takes
/// its note. Returns the standing word standing before the
/// movement.
String applyBookConduct({
  required ClientAccountState account,
  required ClientPerson person,
  required ClientConduct driver,
  required GameDate date,
  required String line,
}) {
  final String before = account.applyConduct(driver, person.temperament);
  account.history.add(ClientHistoryEntry(date: date, text: line));
  _noteCrossing(account, person, before, date);
  return before;
}

/// Applies a second conduct driver without a second history
/// line: the answer's one line already stands in the record;
/// the movement and any crossing are recorded by the crossing
/// note alone.
void _applySecondDriver(
  ClientAccountState account,
  ClientPerson person,
  ClientConduct driver,
  GameDate today,
) {
  final String before = account.applyConduct(driver, person.temperament);
  _noteCrossing(account, person, before, today);
}

// ---------------------------------------------------------------------------
// The making of items: the schedule and the composition. Every
// letter is composed whole at its morning from the banks, by
// the variation engine under the firm's seed and the item's own
// key, and stored as it was made — the tray never recomposes a
// letter it already holds.
// ---------------------------------------------------------------------------

/// The rotation the correspondence schedule deals from after a
/// client's opening letter: the decision kinds and the plain
/// letter, weighted toward the instruction and the meeting by
/// their standing twice in the list. The deal for one letter is
/// the variation hash of the firm seed, the client, and the
/// letter's count — the same deal on every morning it is asked,
/// which is what makes a schedule reproducible from its state.
const List<String> _correspondenceRotation = <String>[
  'changedInstruction',
  'meeting',
  'complaint',
  'orderInstruction',
  'plain',
  'changedInstruction',
  'meeting',
];

/// The round lots an order letter asks in: the era's own board
/// lots, dealt by the same hash.
const List<int> _orderLots = <int>[10, 20, 25, 50];

/// Composes one client's letter: the greeting, the body's
/// paragraphs, the closing sentence where the kind carries one,
/// and the sign-off over the client's name. Every choice is the
/// variation engine's, keyed on the item's id and the part's
/// name, so a letter is one consistent piece of writing and any
/// part of it can be re-derived from the same key.
String _composeLetter({
  required LineBanks banks,
  required int firmSeed,
  required String itemID,
  required ClientPerson person,
  required List<String> paragraphs,
}) {
  final String greeting = banks.pick(
    'greetingHouse',
    seed: firmSeed,
    key: '$itemID:greeting',
  );
  final String closing = banks.pick(
    'closingClient',
    seed: firmSeed,
    key: '$itemID:closing',
  );
  return <String>[
    greeting,
    ...paragraphs,
    '$closing\n${person.name}',
  ].join('\n\n');
}

/// Makes one correspondence item for [person], the [count]-th
/// of that client's letters, dated [date]. The first letter is
/// the opening thanks and carries no decision; the rest deal
/// from the rotation. An order letter whose morning prices no
/// company at all falls back to a plain letter — the pack's
/// opening mornings price the board, so the fallback stands for
/// completeness, not for a case the era can reach.
TrayItem _makeCorrespondence({
  required LineBanks banks,
  required TrayWorld world,
  required ClientPerson person,
  required int count,
  required GameDate date,
}) {
  final String id = '${person.id}-c$count';
  final int seed = world.firmSeed;
  if (count == 1) {
    return TrayItem(
      id: id,
      kind: TrayItemKind.correspondence,
      date: date,
      clientID: person.id,
      subject: banks.pick('subjectOpening', seed: seed, key: '$id:subject'),
      body: _composeLetter(
        banks: banks,
        firmSeed: seed,
        itemID: id,
        person: person,
        paragraphs: <String>[
          banks.compose(
            'openingThanksBody',
            seed: seed,
            key: '$id:body',
            slots: <String, String>{'firm': world.firmName},
          ),
        ],
      ),
    );
  }
  final String dealt = variationPick(
    _correspondenceRotation,
    seed: seed,
    key: '$id:deal',
  );
  final GameDate deadline =
      date.addingDays(trayPatienceDays(person.temperament));
  switch (dealt) {
    case 'changedInstruction':
      final String proposal = banks.pick(
        'instructionProposal',
        seed: seed,
        key: '$id:proposal',
      );
      return TrayItem(
        id: id,
        kind: TrayItemKind.correspondence,
        date: date,
        clientID: person.id,
        subject: banks.pick('subjectInstruction', seed: seed, key: '$id:subject'),
        body: _composeLetter(
          banks: banks,
          firmSeed: seed,
          itemID: id,
          person: person,
          paragraphs: <String>[
            banks.compose(
              'instructionLead',
              seed: seed,
              key: '$id:body',
              slots: <String, String>{'proposal': proposal},
            ),
            banks.pick('instructionClose', seed: seed, key: '$id:close'),
          ],
        ),
        decisionKind: TrayDecisionKind.changedInstruction,
        deadline: deadline,
        instructionText: proposal,
      );
    case 'complaint':
      return TrayItem(
        id: id,
        kind: TrayItemKind.correspondence,
        date: date,
        clientID: person.id,
        subject: banks.pick('subjectComplaint', seed: seed, key: '$id:subject'),
        body: _composeLetter(
          banks: banks,
          firmSeed: seed,
          itemID: id,
          person: person,
          paragraphs: <String>[
            banks.pick('complaintBody', seed: seed, key: '$id:body'),
            banks.pick('complaintClose', seed: seed, key: '$id:close'),
          ],
        ),
        decisionKind: TrayDecisionKind.complaint,
        deadline: deadline,
      );
    case 'meeting':
      return TrayItem(
        id: id,
        kind: TrayItemKind.correspondence,
        date: date,
        clientID: person.id,
        subject: banks.pick('subjectMeeting', seed: seed, key: '$id:subject'),
        body: _composeLetter(
          banks: banks,
          firmSeed: seed,
          itemID: id,
          person: person,
          paragraphs: <String>[
            banks.pick('meetingBody', seed: seed, key: '$id:body'),
            banks.pick('meetingClose', seed: seed, key: '$id:close'),
          ],
        ),
        decisionKind: TrayDecisionKind.meeting,
        deadline: deadline,
      );
    case 'orderInstruction':
      final List<Company> priced = <Company>[
        for (final Company company in world.pack.companies)
          if (world.pack.priceOf(company.id, asOf: date) != null) company,
      ];
      if (priced.isEmpty) {
        break;
      }
      final Company company = variationPick(
        priced,
        seed: seed,
        key: '$id:company',
      );
      final int shares = variationPick(_orderLots, seed: seed, key: '$id:lots');
      return TrayItem(
        id: id,
        kind: TrayItemKind.correspondence,
        date: date,
        clientID: person.id,
        subject: banks.pick('subjectOrder', seed: seed, key: '$id:subject'),
        body: _composeLetter(
          banks: banks,
          firmSeed: seed,
          itemID: id,
          person: person,
          paragraphs: <String>[
            banks.compose(
              'orderBody',
              seed: seed,
              key: '$id:body',
              slots: <String, String>{
                'shares': '$shares',
                'company': company.name,
              },
            ),
            banks.pick('orderClose', seed: seed, key: '$id:close'),
          ],
        ),
        decisionKind: TrayDecisionKind.orderInstruction,
        deadline: deadline,
        orderCompanyID: company.id,
        orderShares: shares,
      );
  }
  // The plain letter: correspondence with nothing to decide.
  return TrayItem(
    id: id,
    kind: TrayItemKind.correspondence,
    date: date,
    clientID: person.id,
    subject: banks.pick('subjectPlain', seed: seed, key: '$id:subject'),
    body: _composeLetter(
      banks: banks,
      firmSeed: seed,
      itemID: id,
      person: person,
      paragraphs: <String>[
        banks.pick('plainBody', seed: seed, key: '$id:body'),
      ],
    ),
  );
}

/// Makes one letter of color for [person], the [count]-th of
/// that client's, dated [date]. The tone is the client's
/// standing word on the letter's own morning (Decision 94): a
/// client standing High writes warmly, a Steady one evenly, a
/// Shaky one coolly — patience read in the client's own words
/// before any figure moves. The letter carries no market fact;
/// the banks see to that, and this maker passes them no slot
/// but the firm's name, which no color bank calls for.
TrayItem _makeColorLetter({
  required LineBanks banks,
  required int firmSeed,
  required ClientPerson person,
  required ClientAccountState account,
  required int count,
  required GameDate date,
}) {
  final String id = '${person.id}-l$count';
  final String word = clientStandingWord(account.standing);
  final String toneBank =
      word == 'High' ? 'colorWarm' : (word == 'Steady' ? 'colorSteady' : 'colorCool');
  final String subjectBank = word == 'High'
      ? 'subjectColorWarm'
      : (word == 'Steady' ? 'subjectColorSteady' : 'subjectColorCool');
  return TrayItem(
    id: id,
    kind: TrayItemKind.color,
    date: date,
    clientID: person.id,
    subject: banks.pick(subjectBank, seed: firmSeed, key: '$id:subject'),
    body: _composeLetter(
      banks: banks,
      firmSeed: firmSeed,
      itemID: id,
      person: person,
      paragraphs: <String>[
        banks.pick(toneBank, seed: firmSeed, key: '$id:body'),
      ],
    ),
  );
}

/// Lays one house memorandum in the tray, in the standing
/// memorandum form — the banked lead over the fact — where an
/// item of its id does not already stand. The tray's own
/// reconciliation makes the book's memoranda; the house's own
/// events reach the tray by this door (the payroll settled, a
/// fixture bought — lib/house.dart), so every memorandum in
/// the tray is made in the one shape and no event is ever
/// noted twice.
void addHouseMemorandum({
  required MessageTrayState tray,
  required LineBanks banks,
  required int firmSeed,
  required String id,
  required GameDate date,
  required String subject,
  required String fact,
}) {
  if (tray.itemFor(id) != null) {
    return;
  }
  tray.items.add(
    _makeMemorandum(
      banks: banks,
      firmSeed: firmSeed,
      id: id,
      date: date,
      subject: subject,
      fact: fact,
    ),
  );
}

/// Makes one house memorandum: the banked lead over the facts
/// of the event, in the office's own plain words. Memoranda
/// duplicate neither the step slip nor the paper (Decision 96):
/// they carry the BOOK's events — a joining, a closing, a
/// standing crossed, the month turned — and no market figure
/// but the two purses the desk itself keeps apart.
TrayItem _makeMemorandum({
  required LineBanks banks,
  required int firmSeed,
  required String id,
  required GameDate date,
  required String subject,
  required String fact,
  String? clientID,
}) {
  final String lead = banks.pick('memoLead', seed: firmSeed, key: '$id:lead');
  return TrayItem(
    id: id,
    kind: TrayItemKind.memorandum,
    date: date,
    clientID: clientID,
    subject: subject,
    body: '$lead $fact',
  );
}

/// Brings one firm's tray forward to [today]: decisions whose
/// patience has run out draw their neglect; the book's events
/// take their memoranda; the month takes its house memorandum;
/// and the letters that have fallen due are made and laid in
/// the tray. Idempotent — a tray already standing at [today]
/// does not change — and returns whether anything moved. The
/// reconciliation is the tray's whole clock discipline: nothing
/// is made before its morning, and nothing is made twice,
/// because the schedule and the made ids stand in the state.
bool reconcileTray({
  required MessageTrayState tray,
  required ClientBookState book,
  required ClientRoster roster,
  required LineBanks banks,
  required TrayWorld world,
  required GameDate today,
}) {
  bool changed = false;
  final int seed = world.firmSeed;

  // Neglect first: a decision whose deadline has passed
  // unanswered draws the law's neglect once, dated the morning
  // its patience ran out, and the item's moment is marked
  // passed. The account may since have closed; a closed
  // account takes no movement, and the moment still passes.
  for (final TrayItem item in tray.items) {
    if (!item.wantsAnswer || item.deadline == null || today <= item.deadline!) {
      continue;
    }
    item.expired = true;
    changed = true;
    final ClientPerson? person =
        item.clientID == null ? null : roster.forClient(item.clientID!);
    final ClientAccountState? account =
        item.clientID == null ? null : book.accountFor(item.clientID!);
    if (person != null && account != null && !account.isClosed) {
      final String before = account.applyConduct(
        ClientConduct.neglect,
        person.temperament,
      );
      account.history.add(
        ClientHistoryEntry(date: item.deadline!, text: kTrayUnansweredLine),
      );
      _noteCrossing(account, person, before, item.deadline!);
    }
  }

  // The book's events, as memoranda. A joining or closing that
  // predates the tray's opening stands in the book's own
  // history already; the tray notes only what its own span has
  // seen, so a late-seated tray invents nothing behind itself.
  for (final ClientAccountState account in book.clients) {
    final ClientPerson? person = roster.forClient(account.clientID);
    if (person == null) {
      continue;
    }
    final String joinID = 'memo-join-${account.clientID}';
    if (account.joinedOn >= tray.openedOn && tray.itemFor(joinID) == null) {
      tray.items.add(
        _makeMemorandum(
          banks: banks,
          firmSeed: seed,
          id: joinID,
          date: account.joinedOn,
          subject: 'A New Client for the Book',
          fact:
              '${person.name} became a client of the firm. The '
              'account opens at standing '
              '${clientStandingWord(account.standing)}.',
          clientID: account.clientID,
        ),
      );
      changed = true;
    }
    final GameDate? closedOn = account.closedOn;
    final String closeID = 'memo-close-${account.clientID}';
    if (closedOn != null &&
        closedOn >= tray.openedOn &&
        tray.itemFor(closeID) == null) {
      tray.items.add(
        _makeMemorandum(
          banks: banks,
          firmSeed: seed,
          id: closeID,
          date: closedOn,
          subject: 'An Account Closed',
          fact:
              'The account of ${person.name} closed. The book '
              'keeps the name and the record of the account.',
          clientID: account.clientID,
        ),
      );
      changed = true;
    }
    // The standing word, noted: the first sight of a client
    // seats the note silently; a word that has since changed
    // takes its memorandum, dated today, and the note moves.
    final String word = clientStandingWord(account.standing);
    final String? noted = tray.lastNotedStandingWord[account.clientID];
    if (noted == null) {
      tray.lastNotedStandingWord[account.clientID] = word;
      changed = true;
    } else if (noted != word) {
      tray.lastNotedStandingWord[account.clientID] = word;
      final String crossID =
          'memo-word-${account.clientID}-${today.year}-${today.month}-${today.day}';
      if (tray.itemFor(crossID) == null) {
        tray.items.add(
          _makeMemorandum(
            banks: banks,
            firmSeed: seed,
            id: crossID,
            date: today,
            subject: 'A Standing Changed',
            fact:
                'The standing of ${person.name} with the firm '
                'now reads $word.',
            clientID: account.clientID,
          ),
        );
      }
      changed = true;
    }
  }

  // The month turned: one house memorandum per month, stating
  // the book as it stands — the key clients open, the pooled
  // book together, and the two purses kept apart in words.
  final String monthKey = trayMonthKey(today);
  if (monthKey != tray.lastMonthlyMemoKey && today > tray.openedOn) {
    tray.lastMonthlyMemoKey = monthKey;
    final int openCount = book.openAccounts.length;
    tray.items.add(
      _makeMemorandum(
        banks: banks,
        firmSeed: seed,
        id: 'memo-month-$monthKey',
        date: today,
        subject: 'The Book at the Turn of the Month',
        fact:
            'The book at the turn of ${formatMonthYear(today)}: '
            '$openCount key ${openCount == 1 ? 'client stands' : 'clients stand'} '
            'open, and ${book.pooled.clientCount} pooled clients '
            'invest together. The firm holds '
            '${formatCents(book.clientCashHeldCents)} of client '
            'money, apart from its own cash of '
            '${formatCents(world.firmCashCents)}.',
      ),
    );
    changed = true;
  }

  // The letters that have fallen due. The schedule seats on
  // first sight of an open client: the first correspondence
  // nine days after the later of the joining and the tray's
  // opening, the first letter of color sixteen days after —
  // the house writes first, and the client's own letters
  // follow in their season.
  for (final ClientAccountState account in book.openAccounts) {
    final ClientPerson? person = roster.forClient(account.clientID);
    if (person == null) {
      continue;
    }
    final GameDate base =
        account.joinedOn > tray.openedOn ? account.joinedOn : tray.openedOn;
    GameDate? nextLetter = tray.nextCorrespondence[account.clientID];
    if (nextLetter == null) {
      nextLetter = base.addingDays(9);
      tray.nextCorrespondence[account.clientID] = nextLetter;
      changed = true;
    }
    if (today >= nextLetter) {
      final int count =
          (tray.correspondenceCounts[account.clientID] ?? 0) + 1;
      tray.correspondenceCounts[account.clientID] = count;
      tray.items.add(
        _makeCorrespondence(
          banks: banks,
          world: world,
          person: person,
          count: count,
          date: nextLetter,
        ),
      );
      final int interval =
          35 + (variationHash('$seed|${account.clientID}|c$count:interval') &
                  0x7fffffffffffffff) %
              29;
      tray.nextCorrespondence[account.clientID] =
          nextLetter.addingDays(interval);
      changed = true;
    }
    GameDate? nextColorDate = tray.nextColor[account.clientID];
    if (nextColorDate == null) {
      nextColorDate = base.addingDays(16);
      tray.nextColor[account.clientID] = nextColorDate;
      changed = true;
    }
    if (today >= nextColorDate) {
      final int count = (tray.colorCounts[account.clientID] ?? 0) + 1;
      tray.colorCounts[account.clientID] = count;
      tray.items.add(
        _makeColorLetter(
          banks: banks,
          firmSeed: seed,
          person: person,
          account: account,
          count: count,
          date: nextColorDate,
        ),
      );
      final int interval =
          42 + (variationHash('$seed|${account.clientID}|l$count:interval') &
                  0x7fffffffffffffff) %
              36;
      tray.nextColor[account.clientID] = nextColorDate.addingDays(interval);
      changed = true;
    }
  }

  // The tray reads in the order the mornings made it: by date,
  // and within a morning by the making order. The sort runs
  // over indices so it is stable — the list's own sort does not
  // promise to keep the order of equals.
  final List<int> order = List<int>.generate(tray.items.length, (int i) => i);
  order.sort((int a, int b) {
    final int byDate = tray.items[a].date.compareTo(tray.items[b].date);
    return byDate != 0 ? byDate : a.compareTo(b);
  });
  bool moved = false;
  for (int i = 0; i < order.length; i++) {
    if (order[i] != i) {
      moved = true;
      break;
    }
  }
  if (moved) {
    final List<TrayItem> sorted = <TrayItem>[
      for (final int index in order) tray.items[index],
    ];
    tray.items
      ..clear()
      ..addAll(sorted);
    changed = true;
  }
  return changed;
}
