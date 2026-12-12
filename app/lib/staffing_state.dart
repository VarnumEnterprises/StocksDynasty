// Stocks Dynasty — staffing state: the candidate pool a firm
// hires its brokers from, and the capacity figures its books
// are judged against — held in the app layer beside the
// household it extends.
//
// Decision 34 (Gregory, Dec 6, 2026) rules the shape: the
// player sets how many brokers work for the firm; the client
// book the firm can serve is capped by its staffing; running
// over capacity strains service — trust falls and clients
// drift away — while spare capacity lets the pooled book
// grow. Decision 37 rules the people: the staff of the era
// is a diverse mix, coming and going over the years while
// the firm persists. Decision 93 rules what a hired broker
// costs and earns: the house pay, on his own book.
//
// This file is the staffing build's data: the capacity
// figures (one tuning block, below), and the Era 1 candidate
// pool — era-true fictional people, authored for the project
// the way the era's client roster was authored, standing in
// code the way the fixture catalog stands (lib/house_state
// .dart). The people carry names and one line of history
// each; no label of gender, race, or origin is printed for
// any of them anywhere (Decision 36's discipline, kept for
// staff as for the founding characters). The hiring, the
// seating of the books, the monthly capacity judgment, and
// the staffing page stand in lib/staffing.dart.
//
// A candidate is not a roster entry: hiring makes one, in
// the household (lib/house_state.dart), at the player's act.
// The board a firm sees — which candidates stand looking for
// a place in a given month — is derived from the firm's seed
// and the month, in lib/staffing.dart, and stands nowhere in
// the save: the same firm in the same month is always
// offered the same board, on every device, forever.

/// TUNING — the capacity figures of Decision 34.
///
/// Decision 34 rules the shape and leaves the numbers to
/// tuning, in its own words: "Exact numbers are tuning, not
/// yet decided." These stand here, in one block, for the
/// 0.4.x balance pass to re-rule in one place:
///
/// - The key figure: one broker serves five key clients
///   well. Decision 18's founding postures seat at most five
///   key clients on the opening morning (Classroom), so a
///   founded firm opens within its one broker's capacity in
///   every difficulty, and the strain arrives only as the
///   book grows — the hiring decision the build exists to
///   pose. Mockup 5's drawing carries example figures of its
///   own (two key clients, fifteen pooled); the drawing's
///   figures could not stand with Decision 18's postures —
///   every founded firm would open over capacity — so the
///   build follows the decisions, as the lane's builds follow
///   the data over a drawing, and the drawing's caption
///   stands superseded by these until the tuning pass rules.
/// - The pooled figure: thirty pooled clients for every
///   broker on staff — the largest founding book (Classroom's
///   thirty) stands exactly at one broker's capacity, and
///   growth past it is the second hiring pressure.
/// - The pooled funds figure is not tuning: the client
///   roster's own seeds carry it — thirty clients and 9,000
///   dollars, twenty and 6,000, twelve and 3,600 — 300
///   dollars a pooled client in every difficulty, the
///   record's own rate, at which growth adds clients and
///   drift takes them away.
/// - The monthly movements: the pooled book grows by two
///   clients in a month where spare capacity stands, and
///   drifts away by two in a month where it stands over
///   capacity — a slow leak and a slow filling, each stated
///   in the tray as it lands.
const int kKeyClientsPerBroker = 5;
const int kPooledClientsPerBroker = 30;
const int kPooledFundsPerClientCents = 30000;
const int kPooledMonthlyGrowthClients = 2;
const int kPooledMonthlyDriftClients = 2;

/// The candidates standing on the board in one month: a
/// small room, never the whole pool — the rest are placed
/// elsewhere this month, and the room turns over as the
/// months do (Decision 37).
const int kStaffingBoardSize = 3;

/// One person looking for a place with a firm: a name and
/// one line of the history they bring. Candidates are
/// fictional people of the era, authored for the project;
/// no candidate twists a real person's name (that rule,
/// Decision 43, belongs to the client book) and no candidate
/// carries a fact about the market, any company, or any
/// price.
class BrokerCandidate {
  const BrokerCandidate({
    required this.id,
    required this.name,
    required this.note,
  });

  /// The candidate's stable id: on hiring it becomes the
  /// broker's roster id in the household.
  final String id;

  /// The candidate's name, as the office prints it.
  final String name;

  /// One plain line on where the candidate has worked: the
  /// whole of what the firm knows before the hiring.
  final String note;
}

/// The Era 1 candidate pool: twelve people, the board drawing
/// three of them in a month under the firm's seed. Later
/// eras take pools of their own when their eras build, on
/// their own authoring.
const List<BrokerCandidate> kEra1StaffCandidates = <BrokerCandidate>[
  BrokerCandidate(
    id: 'margaret-ellison',
    name: 'Margaret Ellison',
    note: 'Came up through the bond department of a Boston '
        'trust company, and ran its order desk for four years.',
  ),
  BrokerCandidate(
    id: 'james-donnelly',
    name: 'James Donnelly',
    note: 'Worked the wire room of a Chicago house through '
        'the break of 1921 and kept his clients through it.',
  ),
  BrokerCandidate(
    id: 'rosa-delgado',
    name: 'Rosa Delgado',
    note: 'Sold Liberty bonds across Texas in 1918 and has '
        'kept a book of her own ever since.',
  ),
  BrokerCandidate(
    id: 'henry-kowalski',
    name: 'Henry Kowalski',
    note: 'A bank examiner before he took a place with a '
        'Detroit house; he reads a balance sheet the way '
        'other men read the tape.',
  ),
  BrokerCandidate(
    id: 'grace-nakamura',
    name: 'Grace Nakamura',
    note: 'Kept the books of a San Francisco importing firm '
        'for six years, in two languages.',
  ),
  BrokerCandidate(
    id: 'walter-boone',
    name: 'Walter Boone',
    note: 'A railroad man first: he knows the rails, the '
        'coal roads, and the men who run them.',
  ),
  BrokerCandidate(
    id: 'edith-farkas',
    name: 'Edith Farkas',
    note: 'Ran the order room of a Cleveland house through '
        'two merger seasons without a lost ticket.',
  ),
  BrokerCandidate(
    id: 'samuel-whitfield',
    name: 'Samuel Whitfield',
    note: 'An insurance man from Atlanta who brought his '
        'whole book with him the last time he moved.',
  ),
  BrokerCandidate(
    id: 'anna-petrov',
    name: 'Anna Petrov',
    note: 'Translated for an export house; her French and '
        'her Russian open doors on two continents.',
  ),
  BrokerCandidate(
    id: 'frank-delaney',
    name: 'Frank Delaney',
    note: 'A curb market runner at seventeen and a customer '
        'man at twenty-five, and hungry for a bigger book.',
  ),
  BrokerCandidate(
    id: 'lillian-cho',
    name: 'Lillian Cho',
    note: 'Figured margin accounts at a Los Angeles house; '
        'nothing in a ledger escapes her.',
  ),
  BrokerCandidate(
    id: 'george-abernathy',
    name: 'George Abernathy',
    note: 'Sold municipal bonds through the South for a New '
        'York house, town by town.',
  ),
];

/// The candidate standing against one id, or null.
BrokerCandidate? staffCandidateFor(String id) {
  for (final BrokerCandidate candidate in kEra1StaffCandidates) {
    if (candidate.id == id) {
      return candidate;
    }
  }
  return null;
}
