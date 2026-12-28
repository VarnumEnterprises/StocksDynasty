import { dateObjectToIso } from "./formatting";
import type {
  LoadedEraData,
  OfferingDecisionRecord,
  OfferingRecord,
  VentureCatalogRecord,
} from "./types";

/**
 * Step 9 — Population Provenance: the retired population, kept as
 * terms of record for saves taken under it, and for nothing else.
 *
 * Until this step the engine authored population in its own code:
 * a synthesized Era 1 offerings desk (three hand-written records
 * plus roster offerings generated from listing dates) and a
 * ten-record venture catalog standing in for the settled one.
 * That population is deleted as population — no desk reads this
 * module, no register loads from it, and nothing in it can be
 * offered, announced, or taken. What stands here is the same
 * records verbatim, frozen, for one purpose: a save written
 * before this step may hold a standing taken under these terms,
 * and the load door (ensureFullGameBooks) seats the taken
 * standing's own record from this annex into the save, so the
 * standing settles on the terms it was taken under, entire —
 * nothing repriced, nothing vanished at the door. Standings
 * taken from this step forward carry their terms in the save
 * itself (seated at the taking), and never read this annex.
 */

export const RETIRED_OFFERING_TERMS: OfferingRecord[] = [
    // Opening-week Off-Roster Staged offering (Firm Book alone, never a held stock position)
    {
      id: "off-klamath-timber-1926",
      name: "Klamath Timber and Land Company",
      tradeLine: "Timber Lands in the Pacific Northwest · Off-Roster Staged Participation",
      companyID: null,
      populationKind: "offRoster",
      completes: true,
      offeringPriceCents: 2000, // $20.00
      allotment: { kind: "fixed", shares: 100 }, // $2,000.00
      roleLabel: "Selling Group Member",
      announcementLeadDays: 0,
      offeringDate: "1926-01-02",
      firstTradingDate: null,
      withdrawalDate: null,
      withdrawalNote: null,
      dateStanding: "exact",
      dateStandingNote: null,
      sourceNote: "Invented Century trial offering · resolves strictly in stages.",
      stages: [
        {
          id: "klamath-fees",
          date: "1926-02-06",
          kind: "fees",
          label: "Selling Group Fees at Closing",
          amountCents: 8000,
        },
        {
          id: "klamath-mark",
          date: "1926-08-07",
          kind: "mark",
          label: "Mid-Year Stumpage Valuation Mark",
          amountCents: 215000,
        },
        {
          id: "klamath-outcome",
          date: "1927-02-05",
          kind: "outcome",
          label: "Final Distribution Settled",
          amountCents: 232000,
        },
      ],
    },
    // Opening-week Withdrawn offering (proves Decision 238 full refund to every taking purse)
    {
      id: "off-interstate-vending-1926",
      name: "Interstate Vending Machine Company",
      tradeLine: "Coin Vending Machines for Stations and Theatres",
      companyID: null,
      populationKind: "withdrawn",
      completes: false,
      offeringPriceCents: 1500, // $15.00
      allotment: { kind: "fixed", shares: 100 }, // $1,500.00
      roleLabel: "Syndicate Participant",
      announcementLeadDays: 0,
      offeringDate: "1926-01-02",
      firstTradingDate: null,
      withdrawalDate: "1926-01-16",
      withdrawalNote:
        "The underwriting syndicate withdrew the issue before allotment. Every subscription dollar stands returned entire with no loss booked.",
      dateStanding: "exact",
      dateStandingNote: null,
      sourceNote: "Invented Century trial offering · withdrawn before issuance.",
    },
    // Standing Ahead off-roster offering so Standing Ahead panel populates on opening morning
    {
      id: "off-atlantic-steamship-1926",
      name: "Atlantic Coastal Steamship Lines",
      tradeLine: "Coastwise Freight and Passenger Vessels · Staged Participation",
      companyID: null,
      populationKind: "offRoster",
      completes: true,
      offeringPriceCents: 2500,
      allotment: { kind: "fixed", shares: 100 }, // $2,500.00
      roleLabel: "Selling Group Member",
      announcementLeadDays: 35,
      offeringDate: "1926-02-06",
      firstTradingDate: null,
      withdrawalDate: null,
      withdrawalNote: null,
      dateStanding: "exact",
      dateStandingNote: null,
      sourceNote: "Invented Century trial offering · announced five weeks ahead.",
      stages: [
        {
          id: "steamship-fees",
          date: "1926-03-06",
          kind: "fees",
          label: "Underwriting Concession at Closing",
          amountCents: 9500,
        },
        {
          id: "steamship-mark",
          date: "1926-10-02",
          kind: "mark",
          label: "Autumn Hull Appraisal Mark",
          amountCents: 262500,
        },
        {
          id: "steamship-outcome",
          date: "1927-06-04",
          kind: "outcome",
          label: "Final Syndicate Redemption",
          amountCents: 281000,
        },
      ],
    },
  ];

export const RETIRED_VENTURE_TERMS: VentureCatalogRecord[] = [
  {
    id: "caribbean-sugar-1926",
    title: "Caribbean Sugar Bonds",
    instrumentLine: "7% First-Mortgage Plantation Sinking Fund Bonds",
    era: 1,
    offerDate: "1926-01-02",
    closingDate: "1926-02-06",
    allottedCents: 350000,
    roleLabel: "Participant",
    summary:
      "A selling-group participation in first-mortgage cane mill bonds backed by Cuban and Puerto Rican grinding estates. Acceptance pledges house capital; the closing calls the commitment on February 6, 1926.",
    sourceNote: "Era 1 Venture Catalog · E1-02 (Dec 24 empty-opening ruling).",
    stages: [
      {
        id: "cs-fees",
        date: "1926-02-06",
        kind: "fees",
        label: "Fees at Closing · Feb 1926",
        amountCents: 5500,
      },
      {
        id: "cs-mark",
        date: "1927-06-04",
        kind: "mark",
        label: "Crop-Year Valuation Mark · Jun 1927",
        amountCents: 364000,
      },
      {
        id: "cs-outcome",
        date: "1928-11-03",
        kind: "outcome",
        label: "Syndicate Redemption Settled · Nov 1928",
        amountCents: 382000,
      },
    ],
  },
  {
    id: "midland-aviation-1926",
    title: "Midland Aviation Syndicate",
    instrumentLine: "Airframe and Contract Airmail Development Units",
    era: 1,
    offerDate: "1926-01-16",
    closingDate: "1926-03-06",
    allottedCents: 600000,
    roleLabel: "Participant",
    summary:
      "A private syndicate funding single-engine mailplanes and midwestern hangar facilities. Pledged capital is called at the March 6, 1926 closing.",
    sourceNote: "Era 1 Venture Catalog · E1-02 (Dec 24 empty-opening ruling).",
    stages: [
      {
        id: "ma-fees",
        date: "1926-03-06",
        kind: "fees",
        label: "Fees at Closing · Mar 1926",
        amountCents: 9000,
      },
      {
        id: "ma-mark",
        date: "1927-09-03",
        kind: "mark",
        label: "Post-Atlantic Flight Mark · Sep 1927",
        amountCents: 690000,
      },
      {
        id: "ma-outcome",
        date: "1929-05-04",
        kind: "outcome",
        label: "Syndicate Distribution Settled · May 1929",
        amountCents: 765000,
      },
    ],
  },
  {
    id: "continental-trust-1926",
    title: "Continental Investment Trust",
    instrumentLine: "Preferred and Common Participation Units",
    era: 1,
    offerDate: "1926-07-03",
    closingDate: "1926-08-07",
    allottedCents: 500000,
    roleLabel: "Participant",
    summary:
      "A closed-end Wall Street investment trust allocating capital across railroads, utilities, and industrial preferred shares.",
    sourceNote: "Era 1 Venture Catalog · E1-02 (Dec 24 empty-opening ruling).",
    stages: [
      {
        id: "ct-fees",
        date: "1926-08-07",
        kind: "fees",
        label: "Fees at Closing · Aug 1926",
        amountCents: 8500,
      },
      {
        id: "ct-mark",
        date: "1928-10-06",
        kind: "mark",
        label: "Bull Market Net Asset Mark · Oct 1928",
        amountCents: 635000,
      },
      {
        id: "ct-outcome",
        date: "1930-06-07",
        kind: "outcome",
        label: "Post-Crash Trust Liquidation · Jun 1930",
        amountCents: 240000,
      },
    ],
  },
  {
    id: "radio-parts-1926",
    title: "Radio Parts Underwriting",
    instrumentLine: "Vacuum Tube and Cabinet Supplier Notes",
    era: 1,
    offerDate: "1926-10-02",
    closingDate: "1926-11-06",
    allottedCents: 400000,
    roleLabel: "Participant",
    summary:
      "Working-capital syndicate financing component makers supplying parlor radio receivers across the Northeast.",
    sourceNote: "Era 1 Venture Catalog · E1-02 (Dec 24 empty-opening ruling).",
    stages: [
      {
        id: "rp-fees",
        date: "1926-11-06",
        kind: "fees",
        label: "Fees at Closing · Nov 1926",
        amountCents: 7000,
      },
      {
        id: "rp-mark",
        date: "1928-04-07",
        kind: "mark",
        label: "Factory Expansion Mark · Apr 1928",
        amountCents: 445000,
      },
      {
        id: "rp-outcome",
        date: "1929-08-03",
        kind: "outcome",
        label: "Final Note Retirement · Aug 1929",
        amountCents: 472000,
      },
    ],
  },
  {
    id: "great-lakes-bulk-1927",
    title: "Great Lakes Bulk Carriers Notes",
    instrumentLine: "6% Ore and Grain Freighter Equipment Trust",
    era: 1,
    offerDate: "1927-05-07",
    closingDate: "1927-06-04",
    allottedCents: 500000,
    roleLabel: "Participant",
    summary:
      "Equipment trust certificates secured by newly launched steel ore freighters operating between Duluth and Cleveland.",
    sourceNote: "Era 1 Venture Catalog · R-1 standard $5,000 selling-group ticket.",
    stages: [
      {
        id: "gl-fees",
        date: "1927-06-04",
        kind: "fees",
        label: "Fees at Closing · Jun 1927",
        amountCents: 9500,
      },
      {
        id: "gl-mark",
        date: "1929-03-02",
        kind: "mark",
        label: "Tonnage Appraisal Mark · Mar 1929",
        amountCents: 515000,
      },
      {
        id: "gl-outcome",
        date: "1931-05-02",
        kind: "outcome",
        label: "Restructured Trust Payout · May 1931",
        amountCents: 425000,
      },
    ],
  },
  // E1-06 — a German municipal dollar loan (the specific city a
  // construction; the class outcome documented; open at era end
  // under Ruling R-3, and carried through the eras at its marks,
  // standing open at $3,750.00 from March 31, 1963, not closed
  // (Decision 182). Ported entire for Step 4 — Era Progression.
  {
    id: "german-municipal-loan",
    title: "A German Municipal Dollar Loan",
    instrumentLine: "Dollar Bonds of a German City",
    era: 1,
    offerDate: "1927-08-08",
    closingDate: "1927-09-12",
    allottedCents: 500000,
    roleLabel: "Participant",
    summary: "A German city offers its dollar bonds in this market, one of the loans of the reconstruction. The currency stands stabilized, the Dawes machinery stands behind the Reich, and German municipal credit has paid its coupons in full since the stabilization. The coupons are high for paper of this standing, and the books close upon the date named below.",
    sourceNote: "Era 1 Venture Catalog · E1-06 — Commercial and Financial Chronicle, Aug 1927 (offer standing Construction; outcome Documented). Ported entire from the settled catalog record for Step 4 — Era Progression: the claim carries through the eras at its marks and stands open at $3,750.00 from March 31, 1963, not closed (Decision 182).",
    carriesIntoNextEra: true,
    stages: [
      {
        id: "gml-fees",
        date: "1927-09-12",
        kind: "fees",
        label: "Fees at Closing · Sep 1927",
        amountCents: 7500,
        note: "The German books closed, and the fees landed.",
      },
      {
        id: "gml-mark-1933",
        date: "1933-06-15",
        kind: "mark",
        label: "Transfer Moratorium Mark · Jun 1933",
        amountCents: 375000,
        note: "The Transfer Moratorium Decree: half the service in foreign exchange, half in Conversion Office scrip.",
      },
      {
        id: "gml-mark-1934",
        date: "1934-06-15",
        kind: "mark",
        label: "Transfer Suspended Mark · Jun 1934",
        amountCents: 200000,
        note: "The Reichsbank has suspended cash transfer altogether; interest is paid into the Conversion Office in marks.",
      },
      {
        id: "gml-mark-1936",
        date: "1936-12-15",
        kind: "mark",
        label: "December 1936 Close Mark · Carried into Era 2",
        amountCents: 200000,
        note: "The claim stands alive in transfer default at the era's end, and the book carries it forward at this mark.",
      },
      {
        id: "gml-mark-1953",
        date: "1953-02-27",
        kind: "mark",
        label: "London Agreement Signed · Feb 1953",
        amountCents: 200000,
        note: "The Agreement on German External Debts is signed at London this day. The municipal claims stand inside it: service to resume on the Agreement’s terms, the maturities extended, the arrears dealt with under its schedules.",
      },
      {
        id: "gml-mark-1953-03",
        date: "1953-03-31",
        kind: "mark",
        label: "Service Resumes Mark · Mar 1953",
        amountCents: 375000,
        note: "Service on the municipal dollar bonds resumes this day at seventy-five percent of the original contractual rate of interest, the maturities extended and the bonds subject to the validation procedures of the companion treaty. The claim stands from this day as a performing adjusted holding, marked at the desk’s figure for the resumption.",
      },
      {
        id: "gml-mark-1953-09",
        date: "1953-09-16",
        kind: "mark",
        label: "Agreement in Force Mark · Sep 1953",
        amountCents: 375000,
        note: "The Agreement has entered into force, on ratification by the Federal Republic, the United States, the United Kingdom, and France. The default that stood since 1934 stands closed in this book; the holding runs on under the Agreement’s terms into the eras ahead.",
      },
      {
        id: "gml-mark-1963",
        date: "1963-03-31",
        kind: "mark",
        label: "Sinking Fund Rises · Mar 1963 — Carried On, Not Closed",
        amountCents: 375000,
        note: "Under Annex I, Article 7(1)(c) of the Agreement on German External Debts, the sinking fund on the loans of the Länder and the municipalities rises this day from one percent to two percent per annum, for loans maturing in 1968 or after, added to the interest payments as a cumulative annuity. The holding carries on, performing, at its mark — carried into the eras ahead, not closed.",
      },
    ],
  },
  {
    id: "peru-external-1928",
    title: "Republic of Peru External Notes",
    instrumentLine: "6% National External Sinking Fund Gold Bonds",
    era: 1,
    offerDate: "1928-03-03",
    closingDate: "1928-04-07",
    allottedCents: 350000,
    roleLabel: "Participant",
    summary:
      "Sovereign dollar bonds floated in New York for public works and port improvements. Unresolved sovereign defaults carry open into Era 2 at December 1936 marks.",
    sourceNote: "Era 1 Venture Catalog · Ruling R-3 Era 1 to Era 2 carry.",
    carriesIntoNextEra: true,
    stages: [
      {
        id: "peru-fees",
        date: "1928-04-07",
        kind: "fees",
        label: "Fees at Closing · Apr 1928",
        amountCents: 6500,
      },
      {
        id: "peru-mark-1931",
        date: "1931-06-06",
        kind: "mark",
        label: "Moratorium Market Mark · Jun 1931",
        amountCents: 98000,
      },
      {
        id: "peru-mark-1936",
        date: "1936-12-26",
        kind: "mark",
        label: "December 1936 Close Mark · Carried into Era 2",
        amountCents: 77000,
      },
    ],
  },
  {
    id: "lehman-corp-1929",
    title: "The Lehman Corporation Syndicate",
    instrumentLine: "Capital Stock Selling Group Allotment",
    era: 1,
    offerDate: "1929-09-07",
    closingDate: "1929-09-28",
    allottedCents: 500000,
    roleLabel: "Participant",
    summary:
      "Autumn 1929 selling-group participation in the newly organized Lehman Corporation. Closes just four weeks before the October panic.",
    sourceNote: "Era 1 Venture Catalog · Ruling R-2 confirmed named record.",
    stages: [
      {
        id: "lc-fees",
        date: "1929-09-28",
        kind: "fees",
        label: "Fees at Closing · Sep 1929",
        amountCents: 11000,
      },
      {
        id: "lc-mark-1930",
        date: "1930-11-01",
        kind: "mark",
        label: "Post-Panic Asset Mark · Nov 1930",
        amountCents: 315000,
      },
      {
        id: "lc-mark-1932",
        date: "1932-07-02",
        kind: "mark",
        label: "Depression Trough Mark · Jul 1932",
        amountCents: 210000,
      },
      {
        id: "lc-outcome",
        date: "1935-12-07",
        kind: "outcome",
        label: "Recovery Realization Settled · Dec 1935",
        amountCents: 618000,
      },
    ],
  },
  // E1-18 — the German Government International Loan, the Young
  // Loan (documented in offer and outcome; the standard $5,000
  // ticket). Ported entire for Step 4 — Era Progression,
  // replacing the young-loan-1930 sketch: its stages run the
  // century, and the record closes at Era 9 opening standing at
  // its carried mark of $4,250.00 (Decision 181).
  {
    id: "young-loan",
    title: "German Government International Loan",
    instrumentLine: "International 5½ Percent Loan 1930 — the American Tranche at 90",
    era: 1,
    offerDate: "1930-06-12",
    closingDate: "1930-06-27",
    allottedCents: 500000,
    roleLabel: "Participant",
    summary: "The American tranche of the German Government International 5½ percent Loan 1930: ninety-eight and a quarter million dollars of a three hundred million world issue in nine countries, thirty-five-year bonds offered at 90 to yield 6.2 percent, the new Bank for International Settlements as trustee. This is the reparations settlement itself, offered to the public as diplomacy in bond form, and oversubscribed everywhere it has been sold.",
    sourceNote: "Era 1 Venture Catalog · E1-18 — Foreign Relations of the United States, 1930 (offer standing Documented; outcome Documented). Ported entire from the settled catalog record for Step 4 — Era Progression, replacing the young-loan-1930 sketch: the record carries through the eras at its marks and closes at Era 9 opening standing at its carried mark of $4,250.00, no fee and no instalment cash booked (Decision 181).",
    carriesIntoNextEra: true,
    stages: [
      {
        id: "yl-fees",
        date: "1930-06-27",
        kind: "fees",
        label: "Fees at Closing · Jun 1930",
        amountCents: 6000,
        note: "The loan's books closed, and the selling group's concession landed.",
      },
      {
        id: "yl-mark-1934",
        date: "1934-06-14",
        kind: "mark",
        label: "Transfer Suspended Mark · Jun 1934",
        amountCents: 275000,
        note: "The Reichsbank suspends cash transfer on the Dawes and Young service alike.",
      },
      {
        id: "yl-mark-1936",
        date: "1936-12-15",
        kind: "mark",
        label: "December 1936 Close Mark · Carried into Era 2",
        amountCents: 275000,
        note: "The claim stands carried in transfer default at the era's end, and the book carries it forward at this mark.",
      },
      {
        id: "yl-mark-1953",
        date: "1953-01-01",
        kind: "mark",
        label: "Conversion Mark · Jan 1953",
        amountCents: 400000,
        note: "The conversion stands from this day: interest on the dollar tranche at five percent from January 1, 1953, ahead of the signature that confirms it. The claim is marked up on the conversion, at the desk’s figure for a performing loan.",
      },
      {
        id: "yl-mark-1953-02",
        date: "1953-02-27",
        kind: "mark",
        label: "London Agreement Mark · Feb 1953",
        amountCents: 425000,
        note: "The Agreement on German External Debts is signed at London: the maturity extended from 1965 to 1980, the arrears of interest recalculated at four and a half percent simple, funding bonds issued for the arrears of 1945 to 1952, and the Bank for International Settlements continuing as trustee for the conversion bonds.",
      },
      {
        id: "yl-mark-1953-09",
        date: "1953-09-16",
        kind: "mark",
        label: "Agreement in Force Mark · Sep 1953",
        amountCents: 425000,
        note: "The Agreement has entered into force. The transfer default that stood since 1934 stands closed; the loan stands as a performing five percent holding to 1980 — and the record itself does not close here: a portion of the interest of 1945 to 1952 stands deferred until a reunification the Agreement does not date, and the tail of it belongs to a later book.",
      },
      {
        id: "yl-mark-1980",
        date: "1980-05-16",
        kind: "mark",
        label: "Exchange-Guarantee Decision · May 1980",
        amountCents: 425000,
        note: "The Arbitral Tribunal of the Agreement on German External Debts delivers its decision this day in the case of the exchange-guarantee clause — Belgium, France, Switzerland, the United Kingdom, and the United States against the Federal Republic — resolving the three treaty texts’ divergence on the least depreciated currency by the interpretation that most closely approaches the Agreement’s object and purpose. The guarantee under which the maturity payment, weeks later, will be calculated stands construed by the treaty’s own tribunal.",
      },
      {
        id: "yl-mark-1980-06",
        date: "1980-06-15",
        kind: "mark",
        label: "Maturity Paid · Jun 1980 — Carried, Not Closed",
        amountCents: 425000,
        note: "The Young Loan conversion bonds reach their maturity this month, the maturity the London Agreement set at 1980 in place of the original 1965, and the principal is repaid, calculated by relation to the Belgian franc as the least depreciated currency of issue. The Bank for International Settlements, trustee for the conversion bonds, states itself unable to agree with the basis and method of the recalculation, the amounts that might become payable on a corrected basis reserved. The holding stands at its mark, principal paid — and the record does not close: the deferred interest of 1945 to 1952 runs on, unpaid in its reunification-deferred part, toward its last payment on October 3, 2010, in a later book. Carried, not closed.",
      },
      {
        id: "yl-mark-1990",
        date: "1990-10-03",
        kind: "mark",
        label: "Reunification · Oct 1990 — Carried, Not Closed",
        amountCents: 425000,
        note: "German reunification is accomplished this day, and the condition on which the Agreement deferred the interest of 1945 to 1952 stands met: the deferred interest — some two hundred and thirty-nine million four hundred thousand marks across the Dawes and Young loans together — becomes payable, and the reunified Federal Republic funds it by issuing twenty-year funding bonds, on which the deferred interest is paid in annual instalments across the twenty years. This stage is an interim event of the tail, and expressly not a settlement: the deferral that defined the holding’s posture since 1953 has ended, the tail runs on its final course on the funding bonds, and the last payment stands on October 3, 2010, in a later book. Carried, not closed.",
      },
      {
        id: "yl-mark-2000",
        date: "2000-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2000",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their tenth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2001",
        date: "2001-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2001",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their eleventh annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2002",
        date: "2002-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2002",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their twelfth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2003",
        date: "2003-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2003",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their thirteenth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2004",
        date: "2004-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2004",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their fourteenth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2005",
        date: "2005-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2005",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their fifteenth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2006",
        date: "2006-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2006",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their sixteenth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2007",
        date: "2007-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2007",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their seventeenth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2008",
        date: "2008-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2008",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their eighteenth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2009",
        date: "2009-10-03",
        kind: "mark",
        label: "Funding Bond Instalment · Oct 2009",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their nineteenth annual instalment this day: the deferred interest of 1945 to 1952 runs on its final course toward its last payment on October 3, 2010, in a later book. An instalment is not a settlement, and the record stands carried, not closed.",
      },
      {
        id: "yl-mark-2010",
        date: "2010-10-03",
        kind: "mark",
        label: "Last Instalment Paid · Oct 2010 — Carried, Not Closed",
        amountCents: 425000,
        note: "The twenty-year funding bonds pay their twentieth and last instalment this day: the deferred interest of 1945 to 1952, funded on the reunification of Germany in 1990, stands paid in full, the last payment of about 69.9 million euro closing the whole deferred account on the Federal Republic’s published record. The payments stand complete in fact, and the record is not closed — not even at its last payment: its closing stands reserved to a later book, in that book’s own era, and the record stands carried, not closed.",
      },
      {
        id: "yl-closing-2020",
        date: "2020-01-01",
        kind: "closing",
        label: "The Record Closed at Its Carried Mark · Jan 2020",
        amountCents: 425000,
        note: "The record closes in this book, at its opening standing, as the rulings of two eras reserved it: the payments stand complete in fact since October 3, 2010, the deferred interest of 1945 to 1952 paid in full on the twenty-year funding bonds, the tail’s course run, and no act of the record remains outstanding in any source read. Entered in Era 1’s catalog in 1930’s standing and carried through nine books, the century’s longest-carried record closes in the century’s last book, at the standing it has carried since its maturity: $4,250 on its $5,000 line, its instalments’ cash on the firm’s line unverified and unbooked to the end. The record stands closed.",
      },
    ],
  },
  // Note: Zero circulars dated in 1934 (historical underwriting drought honored).
  {
    id: "transcontinental-airmail-1935",
    title: "Transcontinental Airmail Debentures",
    instrumentLine: "5% Twin-Engine Fleet Refinancing Notes",
    era: 1,
    offerDate: "1935-04-06",
    closingDate: "1935-05-04",
    allottedCents: 400000,
    roleLabel: "Participant",
    summary:
      "First post-drought private syndicate offering, financing all-metal passenger and mail aircraft for coast-to-coast service.",
    sourceNote: "Era 1 Venture Catalog · Post-1934 recovery issue.",
    stages: [
      {
        id: "ta-fees",
        date: "1935-05-04",
        kind: "fees",
        label: "Fees at Closing · May 1935",
        amountCents: 8000,
      },
      {
        id: "ta-outcome",
        date: "1936-11-07",
        kind: "outcome",
        label: "Debenture Call Settlement · Nov 1936",
        amountCents: 464000,
      },
    ],
  },
];

/**
 * A taken decision on a generated roster offering of the retired
 * desk (ids of the form ipo-<companyID>) carries no annex record:
 * the retired desk generated the record from the pack at load.
 * Its settlement terms are reconstructed at the load door from
 * what the save and the loaded data themselves carry — the
 * decision's own figures (the offering price is the decision's
 * cost over its shares, exact by the taking's arithmetic) and
 * the company's own record (its name and its listing morning,
 * which the retired desk read as the first trading morning).
 * Returns null where the company no longer stands in the loaded
 * data or the decision's figures do not divide exactly, and the
 * caller leaves such a decision standing as recorded.
 */
export function reconstructRetiredRosterOffering(
  data: LoadedEraData,
  decision: OfferingDecisionRecord
): OfferingRecord | null {
  if (!decision.offeringID.startsWith("ipo-")) return null;
  const companyID = decision.offeringID.slice("ipo-".length);
  const company = data.companiesById[companyID];
  if (!company) return null;
  if (decision.shares <= 0 || decision.costCents % decision.shares !== 0) {
    return null;
  }
  return {
    id: decision.offeringID,
    name: company.name,
    tradeLine: `${company.industry} · A New Company Coming to Market`,
    companyID,
    populationKind: "roster",
    completes: true,
    offeringPriceCents: decision.costCents / decision.shares,
    allotment: { kind: "fixed", shares: decision.shares },
    roleLabel: "Selling Group Member",
    announcementLeadDays: 28,
    offeringDate: decision.decisionDate,
    firstTradingDate: dateObjectToIso(company.listingDate),
    withdrawalDate: null,
    withdrawalNote: null,
    dateStanding: "exact",
    dateStandingNote: null,
    sourceNote:
      "Terms of record reconstructed at the load door for a standing taken under the retired desk (Step 9 — Population Provenance).",
  };
}
