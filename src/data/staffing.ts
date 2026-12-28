/**
 * The staffing population (Step 7 — Staffing and Broker Pay;
 * Decisions 34, 36, 37): the candidate pool a firm hires its
 * brokers from, standing as data the way the Technology Tree's
 * register stands as data — the engine carries the law that
 * reads it (src/engine/staffing.ts), and no candidate's terms
 * stand written in engine code.
 *
 * The pool is the settled Era 1 pool of the reference build,
 * ported entire: era-true fictional people, each with one
 * plain line of history and no printed label of gender, race,
 * or origin anywhere (Decision 36's discipline, kept for staff
 * as for the founding characters). No candidate twists a real
 * person's name (Decision 43's rule, which belongs to the
 * client book, is honored here by the same authorship), and no
 * candidate carries a fact about the market, any company, or
 * any price. Later eras take pools of their own authoring when
 * their eras build, on this one's pattern.
 */

/** One person looking for a place with a firm: a name and one line of the history they bring. A candidate is not a roster entry: hiring makes one, at the player's act. */
export interface BrokerCandidate {
  /** The candidate's stable id: on hiring it becomes the broker's roster id. */
  id: string;
  /** The candidate's name, as the office prints it. */
  name: string;
  /** One plain line on where the candidate has worked: the whole of what the firm knows before the hiring. */
  note: string;
}

/**
 * The candidates standing on the board in one month: a small
 * room, never the whole pool — the rest are placed elsewhere
 * this month, and the room turns over as the months do
 * (Decision 37).
 */
export const STAFFING_BOARD_SIZE = 3;

/**
 * The last morning the Era 1 pool stands on the board: the
 * pool is Era 1's own people, and it stands for Era 1's
 * mornings alone. Later eras take pools of their own authoring
 * when their eras build; until one stands, the board in those
 * eras stands empty rather than dealing 1926's people into
 * 2015 (bug sweep, Dec 28, 2026).
 */
export const ERA1_STAFF_POOL_LAST_DATE = "1936-12-31";

/** The Era 1 candidate pool: twelve people, the board drawing three of them in a month under the firm's seed. */
export const ERA1_STAFF_CANDIDATES: BrokerCandidate[] = [
  {
    id: "margaret-ellison",
    name: "Margaret Ellison",
    note: "Came up through the bond department of a Boston trust company, and ran its order desk for four years.",
  },
  {
    id: "james-donnelly",
    name: "James Donnelly",
    note: "Worked the wire room of a Chicago house through the break of 1921 and kept his clients through it.",
  },
  {
    id: "rosa-delgado",
    name: "Rosa Delgado",
    note: "Sold Liberty bonds across Texas in 1918 and has kept a book of her own ever since.",
  },
  {
    id: "henry-kowalski",
    name: "Henry Kowalski",
    note: "A bank examiner before he took a place with a Detroit house; he reads a balance sheet the way other men read the tape.",
  },
  {
    id: "grace-nakamura",
    name: "Grace Nakamura",
    note: "Kept the books of a San Francisco importing firm for six years, in two languages.",
  },
  {
    id: "walter-boone",
    name: "Walter Boone",
    note: "A railroad man first: he knows the rails, the coal roads, and the men who run them.",
  },
  {
    id: "edith-farkas",
    name: "Edith Farkas",
    note: "Ran the order room of a Cleveland house through two merger seasons without a lost ticket.",
  },
  {
    id: "samuel-whitfield",
    name: "Samuel Whitfield",
    note: "An insurance man from Atlanta who brought his whole book with him the last time he moved.",
  },
  {
    id: "anna-petrov",
    name: "Anna Petrov",
    note: "Translated for an export house; her French and her Russian open doors on two continents.",
  },
  {
    id: "frank-delaney",
    name: "Frank Delaney",
    note: "A curb market runner at seventeen and a customer man at twenty-five, and hungry for a bigger book.",
  },
  {
    id: "lillian-cho",
    name: "Lillian Cho",
    note: "Figured margin accounts at a Los Angeles house; nothing in a ledger escapes her.",
  },
  {
    id: "george-abernathy",
    name: "George Abernathy",
    note: "Sold municipal bonds through the South for a New York house, town by town.",
  },
];

/** The candidate standing against one id, or null. */
export function staffCandidateById(id: string): BrokerCandidate | null {
  return ERA1_STAFF_CANDIDATES.find((c) => c.id === id) ?? null;
}
