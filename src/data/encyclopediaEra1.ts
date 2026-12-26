export interface EncyclopediaEntry {
  id: string;
  term: string;
  category: "Equities" | "Company Standing" | "Underwriting & Syndicates" | "Brokerage Operations";
  introducedEra: number;
  summary: string;
  body: string[];
  seeAlso: string[];
}

export const ERA1_ENCYCLOPEDIA_ENTRIES: EncyclopediaEntry[] = [
  {
    id: "allotted-participation",
    term: "Allotted Participation",
    category: "Underwriting & Syndicates",
    introducedEra: 1,
    summary:
      "The fixed share or dollar commitment assigned to a brokerage house inside a private syndicate or new-issue offering.",
    body: [
      "When an underwriting house invites smaller brokerage firms into a private circular, each house receives a fixed allotted participation rather than an open-ended subscription.",
      "Subscribing commits house cash on the date of acceptance and locks that capital until the scheduled maturity or settlement date printed on the circular. Declining keeps house cash liquid for listed trading."
    ],
    seeAlso: ["syndicate", "participant", "stage-reached"]
  },
  {
    id: "dividend",
    term: "Dividend",
    category: "Equities",
    introducedEra: 1,
    summary:
      "A distribution of corporate earnings paid to shareholders of record, either in cash or in additional stock.",
    body: [
      "Listed industrial, railroad, and utility corporations ordinarily declare quarterly cash dividends per share held on the record Saturday. Cash dividends settle directly into the ledger of the account that owns the shares.",
      "Certain corporations also declare stock dividends—such as a twenty-one-for-twenty distribution—which add whole shares to existing positions without a cash outlay. Reading the cash journal distinguishes dividend income from trading gains."
    ],
    seeAlso: ["shares-outstanding", "earnings-per-share", "segregated-client-account"]
  },
  {
    id: "earnings-per-share",
    term: "Earnings Per Share",
    category: "Company Standing",
    introducedEra: 1,
    summary:
      "Net corporate profit for a reporting period divided by the total number of common shares outstanding.",
    body: [
      "Earnings per share measures how much profit each common share earned after operating costs, interest on bonds, and taxes.",
      "Experienced brokers compare earnings per share against the quoted share price and the cash dividend rate to judge whether a dividend is comfortably covered or stretched during a contraction."
    ],
    seeAlso: ["dividend", "shares-outstanding", "industry"]
  },
  {
    id: "employees",
    term: "Employees",
    category: "Company Standing",
    introducedEra: 1,
    summary:
      "The reported workforce headcount of a listed corporation across its plants, mills, rail lines, and offices.",
    body: [
      "Headcount reflects the physical scale of a corporation and its exposure to wage agreements, factory utilization, and regional labor conditions.",
      "During sharp industrial slumps such as 1930 through 1933, shifts in employment alongside newspaper dispatches often signal whether an issuer is defending margins or cutting back production."
    ],
    seeAlso: ["industry", "founded", "earnings-per-share"]
  },
  {
    id: "fixed-commission",
    term: "Fixed Exchange Commission",
    category: "Brokerage Operations",
    introducedEra: 1,
    summary:
      "The mandatory per-share brokerage schedule set by Exchange rules from 1924 through 1937 on every executed buy or sell order.",
    body: [
      "Under the 1924 Exchange schedule, member houses charge a fixed commission per share scaled to the quoted share price, with a minimum fee on small tickets. Neither discounts nor negotiated rebates are permitted.",
      "When your firm trades for the house account, commission is paid to the clearing schedule. When you execute a signed client order, your firm earns that fixed commission directly into house cash."
    ],
    seeAlso: ["fractional-eighths", "segregated-client-account"]
  },
  {
    id: "founded",
    term: "Founded",
    category: "Company Standing",
    introducedEra: 1,
    summary:
      "The founding year of a listed corporation or its principal predecessor enterprise.",
    body: [
      "A corporation's founding year indicates how many business cycles, panics, and tariff regimes its management and balance sheet have already weathered.",
      "Older railroad and utility names typically carry deeper bond markets and established dividend records, whereas younger radio, aviation, and chain-store enterprises move more sharply on sentiment."
    ],
    seeAlso: ["industry", "employees", "shares-outstanding"]
  },
  {
    id: "fractional-eighths",
    term: "Fractional Eighths",
    category: "Equities",
    introducedEra: 1,
    summary:
      "The traditional Wall Street quotation convention expressing share prices in whole dollars and eighths of a dollar (12.5 cents each).",
    body: [
      "From the earliest days of the New York Stock Exchange until decimalization in 2001, listed shares traded in eighths of a point: 1/8, 1/4, 3/8, 1/2, 5/8, 3/4, and 7/8.",
      "A quotation of 68 3/4 equals $68.75 per share. Settlement multiplies the exact fractional price by whole shares and settles to the exact cent."
    ],
    seeAlso: ["fixed-commission", "trans-lux"]
  },
  {
    id: "industry",
    term: "Industry",
    category: "Company Standing",
    introducedEra: 1,
    summary:
      "The commercial sector in which a listed corporation generates its principal revenue.",
    body: [
      "Grouping listed companies by industry—such as Railroads, Utilities, Steel, Motors, Radio, or Grain—helps a broker balance a house portfolio against sector-wide shocks.",
      "A crop collapse or freight slump can depress every company in a single industry simultaneously even when broader industrial shares hold steady."
    ],
    seeAlso: ["founded", "employees", "earnings-per-share"]
  },
  {
    id: "participant",
    term: "Participant",
    category: "Underwriting & Syndicates",
    introducedEra: 1,
    summary:
      "A brokerage firm or private investor who accepts a stated allocation inside a financing syndicate.",
    body: [
      "Each participant commits capital according to the terms of the syndicate circular and shares proportionally in the agreed coupon, fee, or maturity payout.",
      "Unlike listed shares on the Quotations Board, a private participant ticket cannot be sold on the Saturday floor prior to its resolution date."
    ],
    seeAlso: ["allotted-participation", "syndicate", "stage-reached"]
  },
  {
    id: "segregated-client-account",
    term: "Segregated Client Account",
    category: "Brokerage Operations",
    introducedEra: 1,
    summary:
      "A client ledger held strictly apart from the brokerage house's own capital and securities.",
    body: [
      "Client cash and client-owned shares belong solely to the customer and may never be commingled with house funds or used to pay firm salaries.",
      "When a key client delivers a signed order slip to the wooden desk tray, principal settles against the client's segregated cash while the brokerage house earns only the fixed Exchange commission."
    ],
    seeAlso: ["fixed-commission", "dividend"]
  },
  {
    id: "shares-outstanding",
    term: "Shares Outstanding",
    category: "Company Standing",
    introducedEra: 1,
    summary:
      "The total count of common shares currently issued and held by all investors, institutions, and insiders.",
    body: [
      "Multiplying shares outstanding by the Saturday closing quotation yields the total market capitalization of the enterprise.",
      "Stock dividends and splits increase shares outstanding while reducing the per-share quotation proportionally, leaving each shareholder's fraction of the company unchanged."
    ],
    seeAlso: ["dividend", "earnings-per-share", "founded"]
  },
  {
    id: "stage-reached",
    term: "Stage Reached",
    category: "Underwriting & Syndicates",
    introducedEra: 1,
    summary:
      "The operational milestone attained by a private venture or syndicate offering between subscription and final settlement.",
    body: [
      "Private underwritings progress through defined stages: circular offered on the desk tray, active participation subscribed, operational milestone review, and final settlement or maturity payout.",
      "Tracking the stage reached lets a managing partner plan house liquidity before capital returns to the cash ledger."
    ],
    seeAlso: ["syndicate", "allotted-participation", "participant"]
  },
  {
    id: "syndicate",
    term: "Syndicate",
    category: "Underwriting & Syndicates",
    introducedEra: 1,
    summary:
      "A temporary alliance of investment bankers and brokerage houses formed to underwrite and distribute a private or public issue.",
    body: [
      "By pooling capital across several participants, a syndicate finances railroads, utilities, or industrial ventures larger than any single street-level brokerage house could shoulder alone.",
      "Circulars arrive in the wooden desk tray with fixed participation tickets and stated maturity dates."
    ],
    seeAlso: ["allotted-participation", "participant", "stage-reached"]
  },
  {
    id: "trans-lux",
    term: "Trans-Lux Daylight Ticker",
    category: "Brokerage Operations",
    introducedEra: 1,
    summary:
      "An illuminated wall projection screen introduced on Wall Street in the late 1920s to display moving Exchange quotations in daylight.",
    body: [
      "Before wall projection screens arrived in the Supply Catalog in January 1927, brokers and clerks crowded around the glass-dome brass ticker to read narrow paper tape.",
      "Installing the Trans-Lux Daylight Ticker projects live quotations in warm amber across the upper office wall so every person in the room sees price changes immediately."
    ],
    seeAlso: ["fractional-eighths", "fixed-commission"]
  }
];

export const ENCYCLOPEDIA_BY_ID: Record<string, EncyclopediaEntry> = Object.fromEntries(
  ERA1_ENCYCLOPEDIA_ENTRIES.map((entry) => [entry.id, entry])
);

export function getSortedEncyclopediaEntries(): EncyclopediaEntry[] {
  return [...ERA1_ENCYCLOPEDIA_ENTRIES].sort((a, b) => a.term.localeCompare(b.term));
}

export function searchEncyclopediaEntries(query: string): EncyclopediaEntry[] {
  const normalized = query.trim().toLowerCase();
  const sorted = getSortedEncyclopediaEntries();
  if (!normalized) return sorted;
  return sorted.filter((entry) => {
    const haystack = [entry.term, entry.category, entry.summary, ...entry.body]
      .join(" ")
      .toLowerCase();
    return haystack.includes(normalized);
  });
}
