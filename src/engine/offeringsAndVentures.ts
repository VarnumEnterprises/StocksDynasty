import { dateObjectToIso, formatDateMedium, formatMoney } from "./formatting";
import type {
  GameState,
  HoldingPosition,
  LedgerEntry,
  LoadedEraData,
  MarketPack,
  NewIssuesBookState,
  OfferingDecisionRecord,
  OfferingRecord,
  VentureBookState,
  VentureCatalogRecord,
  VentureHoldingRecord,
  WeekNotice,
} from "./types";

/* ==================== DATE HELPERS ==================== */

function shiftIsoDays(isoDate: string, deltaDays: number): string {
  const [y, m, d] = isoDate.split("-").map(Number);
  const dt = new Date(Date.UTC(y ?? 1926, (m ?? 1) - 1, d ?? 1));
  dt.setUTCDate(dt.getUTCDate() + deltaDays);
  const ny = dt.getUTCFullYear();
  const nm = String(dt.getUTCMonth() + 1).padStart(2, "0");
  const nd = String(dt.getUTCDate()).padStart(2, "0");
  return `${ny}-${nm}-${nd}`;
}

export function getOfferingAnnouncementDate(offering: OfferingRecord): string {
  return shiftIsoDays(offering.offeringDate, -offering.announcementLeadDays);
}

/* ==================== ERA 1 TRIAL NEW ISSUES OFFERINGS (Decisions 231–240) ==================== */

/**
 * Returns pack.offerings when Muse's compiled pack includes offerings.
 * Otherwise builds Era 1 trial offerings strictly aligned to the pack's real post-opening
 * listing dates (Decision 233) plus off-roster staged and withdrawn offerings so every
 * Mockup 50 standing is playable.
 */
export function resolvePackOfferings(pack: MarketPack): OfferingRecord[] {
  if (pack.offerings && pack.offerings.length > 0) {
    return [...pack.offerings].sort((a, b) =>
      a.offeringDate.localeCompare(b.offeringDate)
    );
  }

  const offerings: OfferingRecord[] = [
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

  // Align roster IPOs strictly to post-opening companies in the loaded pack (Decision 233)
  const firstPackDate = pack.series[0]?.points[0]
    ? dateObjectToIso(pack.series[0].points[0].date)
    : "1926-01-02";

  const firstPriceByCompany: Record<string, number> = {};
  const unitPerDollar =
    pack.priceUnit === "sixteenths"
      ? 16
      : pack.priceUnit === "cents"
        ? 100
        : 8;
  for (const s of pack.series) {
    if (s.points.length > 0) {
      const sorted = [...s.points].sort((a, b) =>
        dateObjectToIso(a.date).localeCompare(dateObjectToIso(b.date))
      );
      const firstPt = sorted[0]!;
      const closeCents = Math.round((firstPt.closeEighths * 100) / unitPerDollar);
      firstPriceByCompany[s.companyID] = closeCents;
    }
  }

  let rosterIdx = 0;
  for (const company of pack.companies) {
    const listIso = dateObjectToIso(company.listingDate);
    if (listIso <= firstPackDate) continue;
    const firstCloseCents = firstPriceByCompany[company.id] ?? 2500;
    // Offer price set cleanly at a round whole-dollar subscription price near opening close
    const offerPriceCents = Math.max(
      500,
      Math.round((firstCloseCents * 0.94) / 100) * 100
    );
    const offeringDate = shiftIsoDays(listIso, -7);
    const useOfferRange = rosterIdx % 2 === 1;
    offerings.push({
      id: `ipo-${company.id}`,
      name: company.name,
      tradeLine: `${company.industry} · A New Company Coming to Market`,
      companyID: company.id,
      populationKind: "roster",
      completes: true,
      offeringPriceCents: offerPriceCents,
      allotment: useOfferRange
        ? { kind: "range", minShares: 20, maxShares: 120, stepShares: 10 }
        : { kind: "fixed", shares: 50 },
      roleLabel: useOfferRange ? "Co-Underwriter" : "Selling Group Member",
      announcementLeadDays: 28,
      offeringDate,
      firstTradingDate: listIso,
      withdrawalDate: null,
      withdrawalNote: null,
      dateStanding: "exact",
      dateStandingNote: null,
      sourceNote: `Aligned to ${company.name} first trading morning on ${formatDateMedium(listIso)} in ${pack.packID}.`,
    });
    rosterIdx += 1;
  }

  return offerings.sort((a, b) => a.offeringDate.localeCompare(b.offeringDate));
}

/**
 * Converts one offering record as the compiled packs carry it
 * (the pack schema: DateObject dates, a population kind, and a
 * sizing form) into this build's OfferingRecord shape. The trial
 * packs carry exactly two such records — Varnum Enterprises in
 * Era 6 and MCK Records in Era 8, both roster arrivals on a fixed
 * ticket — and the century loader (Step 4 — Era Progression)
 * seats them on the desk through this one conversion, figures
 * and dates untouched.
 */
export function convertPackOffering(raw: unknown): OfferingRecord | null {
  if (!raw || typeof raw !== "object") return null;
  const r = raw as Record<string, unknown>;
  const dateIso = (v: unknown): string | null => {
    if (typeof v === "string") return v;
    if (v && typeof v === "object") {
      const d = v as { year?: number; month?: number; day?: number };
      if (
        typeof d.year === "number" &&
        typeof d.month === "number" &&
        typeof d.day === "number"
      ) {
        return dateObjectToIso({ year: d.year, month: d.month, day: d.day });
      }
    }
    return null;
  };
  const offeringDate = dateIso(r.offeringDate);
  if (!offeringDate || typeof r.id !== "string") return null;
  const allotted =
    typeof r.allottedShares === "number" ? r.allottedShares : 50;
  return {
    id: r.id,
    name: typeof r.name === "string" ? r.name : r.id,
    tradeLine: typeof r.tradeLine === "string" ? r.tradeLine : "",
    companyID: typeof r.companyID === "string" ? r.companyID : null,
    populationKind: "roster",
    completes: r.completes !== false,
    offeringPriceCents:
      typeof r.offeringPriceCents === "number" ? r.offeringPriceCents : 0,
    allotment: { kind: "fixed", shares: allotted },
    roleLabel: typeof r.role === "string" ? r.role : "Participant",
    announcementLeadDays:
      typeof r.announcementLeadDays === "number" ? r.announcementLeadDays : 0,
    offeringDate,
    firstTradingDate: dateIso(r.firstTradingDate),
    withdrawalDate: null,
    withdrawalNote: null,
    dateStanding: r.dateStanding === "bounded" ? "bounded" : "exact",
    dateStandingNote: null,
    sourceNote: typeof r.sourceNote === "string" ? r.sourceNote : "",
  };
}

/* ==================== ERA 1 VENTURE CATALOG (Strictly Separate per Decision 232) ==================== */

/**
 * Era 1 Venture Syndicate Circulars (Decisions 49–77a, Ruling R-1 $5,000 standard ticket,
 * Ruling R-3 Dec 1936 era carry-forward, 1934 underwriting drought honored with zero 1934 circulars,
 * and Dec 24 Venture Opening Fix: book opens EMPTY, early 1926 issues stand as decidable circulars).
 */
export const ERA1_VENTURE_CATALOG: VentureCatalogRecord[] = [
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

/* ==================== EMPTY BOOK SEEDS ==================== */

export function createEmptyNewIssuesBook(openingDate: string): NewIssuesBookState {
  return {
    decisions: [],
    lastReconciledDate: openingDate,
  };
}

/**
 * Dec 24 Venture Opening Fix: Founding holds ZERO ventures.
 */
export function createEmptyVentureBook(openingDate: string): VentureBookState {
  return {
    holdings: [],
    passedIds: [],
    lastReconciledDate: openingDate,
    cumulativeFeesCollectedCents: 0,
    cumulativeOutcomesSettledCents: 0,
  };
}

/* ==================== NEW ISSUES DESK QUERIES & ACTIONS ==================== */

export type OfferingStandingKind =
  | "unannounced"
  | "standingAhead"
  | "open"
  | "held"
  | "offRosterActive"
  | "withdrawn"
  | "settled"
  | "lapsed";

export function getOfferingDecision(
  book: NewIssuesBookState,
  offeringID: string,
  bookKey: string
): OfferingDecisionRecord | null {
  return (
    book.decisions.find(
      (d) => d.offeringID === offeringID && d.bookKey === bookKey
    ) ?? null
  );
}

export function getOfferingStandingOnDate(
  offering: OfferingRecord,
  book: NewIssuesBookState,
  currentDate: string
): OfferingStandingKind {
  const announceDate = getOfferingAnnouncementDate(offering);
  if (currentDate < announceDate) return "unannounced";

  // Withdrawal is checked ahead of every other standing (Decision 238)
  if (
    !offering.completes &&
    offering.withdrawalDate &&
    currentDate >= offering.withdrawalDate
  ) {
    return "withdrawn";
  }

  const takenAny = book.decisions.some(
    (d) => d.offeringID === offering.id && d.action === "taken"
  );

  if (currentDate < offering.offeringDate) {
    return "standingAhead";
  }

  if (currentDate === offering.offeringDate) {
    return "open";
  }

  // After offering morning
  if (offering.populationKind === "roster") {
    if (
      takenAny &&
      offering.firstTradingDate &&
      currentDate < offering.firstTradingDate
    ) {
      return "held";
    }
    if (
      takenAny &&
      offering.firstTradingDate &&
      currentDate >= offering.firstTradingDate
    ) {
      return "settled";
    }
    return "lapsed";
  }

  if (offering.populationKind === "offRoster") {
    const firmDec = getOfferingDecision(book, offering.id, "firm");
    if (firmDec?.action === "taken") {
      return firmDec.settled ? "settled" : "offRosterActive";
    }
    return "lapsed";
  }

  // Never-completes offering between offeringDate and withdrawalDate
  return takenAny ? "held" : "lapsed";
}

/**
 * Decision 239 Second Seat: Company order-ticket offering standing line.
 * Never reveals any offering before its own announcement morning.
 */
export function getCompanyOfferingStandingLine(
  data: LoadedEraData,
  state: GameState,
  companyID: string
): string | null {
  const offering = data.offerings.find((o) => o.companyID === companyID);
  if (!offering) return null;

  const standing = getOfferingStandingOnDate(
    offering,
    state.newIssuesBook,
    state.currentDate
  );
  if (standing === "unannounced") return null;

  const firmDec = getOfferingDecision(state.newIssuesBook, offering.id, "firm");
  switch (standing) {
    case "standingAhead":
      return `New Issue Announced: Offering morning ${formatDateMedium(offering.offeringDate)} at ${formatMoney(offering.offeringPriceCents)} per share; first trading ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "to be set"}.`;
    case "open":
      return `New Issue Open This Morning at ${formatMoney(offering.offeringPriceCents)} per share on The New Issues Desk.`;
    case "held":
      return firmDec?.action === "taken"
        ? `New Issue Allotment Held: ${firmDec.shares} shares subscribed at ${formatMoney(offering.offeringPriceCents)} per share; first trading ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "ahead"}.`
        : `New Issue subscribed awaiting first trading on ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "the board"}.`;
    case "settled":
      return firmDec?.action === "taken"
        ? `Come to Market: Firm allotment of ${firmDec.shares} shares seated at ${formatMoney(offering.offeringPriceCents)} per share on ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "opening morning"}.`
        : `Come to Market on ${offering.firstTradingDate ? formatDateMedium(offering.firstTradingDate) : "its opening morning"}.`;
    case "withdrawn":
      return "New Issue Withdrawn: The offering did not complete; all subscriptions returned entire.";
    default:
      return null;
  }
}

/**
 * Decision 231, 235, 236, 98:
 * Take or Pass an open offering on its offering morning for either "firm"
 * or a specific open Key Client Account (strict money wall in both directions).
 */
export function decideOfferingAllotment(
  data: LoadedEraData,
  state: GameState,
  offeringID: string,
  bookKey: string,
  take: boolean,
  requestedShares?: number
): { state: GameState; ok: boolean; message: string } {
  const offering = data.offerings.find((o) => o.id === offeringID);
  if (!offering) {
    return { state, ok: false, message: "That offering is not on the desk." };
  }

  const standing = getOfferingStandingOnDate(
    offering,
    state.newIssuesBook,
    state.currentDate
  );
  if (standing !== "open") {
    return {
      state,
      ok: false,
      message: "Allotment decisions may be taken only on the offering morning.",
    };
  }

  const existing = getOfferingDecision(state.newIssuesBook, offeringID, bookKey);
  if (existing) {
    return {
      state,
      ok: false,
      message: "A decision already stands recorded for this book on this offering.",
    };
  }

  if (offering.populationKind === "offRoster" && bookKey !== "firm") {
    return {
      state,
      ok: false,
      message:
        "Off-roster staged participations are carried on the firm book alone.",
    };
  }

  if (!take) {
    const passRec: OfferingDecisionRecord = {
      offeringID,
      bookKey,
      action: "passed",
      decisionDate: state.currentDate,
      shares: 0,
      costCents: 0,
      settled: true,
      refunded: false,
      landedStageIds: [],
      feesCollectedCents: 0,
      standingValueCents: 0,
    };
    return {
      state: {
        ...state,
        newIssuesBook: {
          ...state.newIssuesBook,
          decisions: [...state.newIssuesBook.decisions, passRec],
        },
      },
      ok: true,
      message: `Passed on ${offering.name} (${bookKey === "firm" ? "Firm Book" : "Client Book"}).`,
    };
  }

  // Determine exact share count from fixed ticket or offer range
  let shares: number;
  if (offering.allotment.kind === "fixed") {
    shares = offering.allotment.shares;
  } else {
    const raw = requestedShares ?? offering.allotment.minShares;
    if (
      !Number.isInteger(raw) ||
      raw < offering.allotment.minShares ||
      raw > offering.allotment.maxShares
    ) {
      return {
        state,
        ok: false,
        message: `Select between ${offering.allotment.minShares} and ${offering.allotment.maxShares} shares for this offering.`,
      };
    }
    shares = raw;
  }

  const costCents = shares * offering.offeringPriceCents;

  // Firm Book take
  if (bookKey === "firm") {
    if (state.cashCents < costCents) {
      return {
        state,
        ok: false,
        message: `Firm cash (${formatMoney(state.cashCents)}) is below the ${formatMoney(costCents)} allotment cost.`,
      };
    }
    const dec: OfferingDecisionRecord = {
      offeringID,
      bookKey: "firm",
      action: "taken",
      decisionDate: state.currentDate,
      shares,
      costCents,
      settled: false,
      refunded: false,
      landedStageIds: [],
      feesCollectedCents: 0,
      standingValueCents: costCents,
    };
    const entry: LedgerEntry = {
      id: `ipo-take-firm-${offeringID}-${state.currentDate}`,
      date: state.currentDate,
      category: "venture",
      summary: `Subscribed firm allotment in ${offering.name}: ${shares} shares at ${formatMoney(offering.offeringPriceCents)} (${formatMoney(costCents)}).`,
      cashDeltaCents: -costCents,
    };
    return {
      state: {
        ...state,
        cashCents: state.cashCents - costCents,
        history: [entry, ...state.history],
        newIssuesBook: {
          ...state.newIssuesBook,
          decisions: [...state.newIssuesBook.decisions, dec],
        },
      },
      ok: true,
      message: `Firm Book allotment taken: ${shares} shares of ${offering.name} (${formatMoney(costCents)}).`,
    };
  }

  // Key Client Book take (Decision 236 & Decision 98 strict wall)
  const clientIdx = state.clientBook.keyClients.findIndex(
    (c) => c.id === bookKey
  );
  if (clientIdx < 0) {
    return { state, ok: false, message: "Client account not found." };
  }
  const acct = state.clientBook.keyClients[clientIdx]!;
  if (acct.closedDate !== null) {
    return {
      state,
      ok: false,
      message: "Closed client accounts cannot subscribe to new issues.",
    };
  }
  if (acct.cashCents < costCents) {
    return {
      state,
      ok: false,
      message: `Client account holds ${formatMoney(acct.cashCents)}, below the ${formatMoney(costCents)} allotment.`,
    };
  }

  const dec: OfferingDecisionRecord = {
    offeringID,
    bookKey,
    action: "taken",
    decisionDate: state.currentDate,
    shares,
    costCents,
    settled: false,
    refunded: false,
    landedStageIds: [],
    feesCollectedCents: 0,
    standingValueCents: costCents,
  };

  const clientEntry: LedgerEntry = {
    id: `ipo-take-${bookKey}-${offeringID}-${state.currentDate}`,
    date: state.currentDate,
    category: "client",
    summary: `Subscribed client allotment in ${offering.name}: ${shares} shares at ${formatMoney(offering.offeringPriceCents)} (${formatMoney(costCents)}).`,
    cashDeltaCents: -costCents,
  };

  const nextKeyClients = [...state.clientBook.keyClients];
  nextKeyClients[clientIdx] = {
    ...acct,
    cashCents: acct.cashCents - costCents,
    history: [clientEntry, ...acct.history],
  };

  return {
    state: {
      ...state,
      clientBook: {
        ...state.clientBook,
        keyClients: nextKeyClients,
      },
      newIssuesBook: {
        ...state.newIssuesBook,
        decisions: [...state.newIssuesBook.decisions, dec],
      },
    },
    ok: true,
    message: `Client Book allotment taken in ${offering.name} (${shares} shares, ${formatMoney(costCents)} from segregated client funds).`,
  };
}

/**
 * Reconciles all New Issues Desk settlements between fromDate (exclusive) and toDate (inclusive):
 * - Withdrawn offerings refund 100% to the exact purse that took them (Decision 238)
 * - Roster offerings seat taken shares into firm or client holdings on firstTradingDate (Decision 233)
 * - Off-roster offerings land fees, marks, and final outcomes on their dates (Decision 232)
 */
export function reconcileNewIssuesStep(
  data: LoadedEraData,
  book: NewIssuesBookState,
  firmCashIn: number,
  firmHoldingsIn: Record<string, HoldingPosition>,
  keyClientsIn: GameState["clientBook"]["keyClients"],
  fromDate: string,
  toDate: string
): {
  book: NewIssuesBookState;
  firmCashCents: number;
  firmHoldings: Record<string, HoldingPosition>;
  keyClients: GameState["clientBook"]["keyClients"];
  firmEntries: LedgerEntry[];
  notices: WeekNotice[];
} {
  let firmCashCents = firmCashIn;
  const firmHoldings: Record<string, HoldingPosition> = Object.fromEntries(
    Object.entries(firmHoldingsIn).map(([k, v]) => [k, { ...v }])
  );
  const keyClients = keyClientsIn.map((c) => ({
    ...c,
    holdings: Object.fromEntries(
      Object.entries(c.holdings).map(([k, v]) => [k, { ...v }])
    ),
    history: [...c.history],
  }));
  const firmEntries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];

  // Announce newly opening offerings this morning
  for (const offering of data.offerings) {
    if (offering.offeringDate > fromDate && offering.offeringDate <= toDate) {
      notices.push({
        date: offering.offeringDate,
        kind: "offering",
        text: `New Issue Open This Morning on The New Issues Desk: ${offering.name} at ${formatMoney(offering.offeringPriceCents)} per share.`,
      });
    }
  }

  const nextDecisions = book.decisions.map((orig) => {
    const dec = { ...orig, landedStageIds: [...orig.landedStageIds] };
    if (dec.action !== "taken" || dec.settled) return dec;

    const offering = data.offerings.find((o) => o.id === dec.offeringID);
    if (!offering) return dec;

    // 1. Check withdrawal first (Decision 238: full refund, zero loss)
    if (
      !offering.completes &&
      offering.withdrawalDate &&
      offering.withdrawalDate <= toDate &&
      !dec.refunded
    ) {
      dec.refunded = true;
      dec.settled = true;
      dec.standingValueCents = 0;

      if (dec.bookKey === "firm") {
        firmCashCents += dec.costCents;
        const text = `Withdrawn Offering Refund: ${offering.name} did not complete; ${formatMoney(dec.costCents)} returned entire to firm cash.`;
        firmEntries.push({
          id: `ipo-refund-firm-${offering.id}-${toDate}`,
          date: toDate,
          category: "venture",
          summary: text,
          cashDeltaCents: dec.costCents,
        });
        notices.push({ date: toDate, kind: "offering", text });
      } else {
        const cIdx = keyClients.findIndex((c) => c.id === dec.bookKey);
        if (cIdx >= 0) {
          const acct = keyClients[cIdx]!;
          acct.cashCents += dec.costCents;
          acct.history.unshift({
            id: `ipo-refund-${acct.id}-${offering.id}-${toDate}`,
            date: toDate,
            category: "client",
            summary: `Withdrawn Offering Refund: ${offering.name} did not complete; ${formatMoney(dec.costCents)} returned entire to client account.`,
            cashDeltaCents: dec.costCents,
          });
          notices.push({
            date: toDate,
            kind: "offering",
            text: `${offering.name} withdrawn: ${formatMoney(dec.costCents)} refunded entire to segregated client account.`,
          });
        }
      }
      return dec;
    }

    // 2. Roster offering seats shares on firstTradingDate (Decision 233)
    if (
      offering.populationKind === "roster" &&
      offering.companyID &&
      offering.firstTradingDate &&
      offering.firstTradingDate <= toDate
    ) {
      dec.settled = true;
      if (dec.bookKey === "firm") {
        const cur = firmHoldings[offering.companyID] ?? {
          shares: 0,
          totalCostBasisCents: 0,
        };
        cur.shares += dec.shares;
        cur.totalCostBasisCents += dec.costCents;
        firmHoldings[offering.companyID] = cur;
        const text = `New Issue Seated: ${dec.shares} shares of ${offering.name} entered firm holdings at ${formatMoney(offering.offeringPriceCents)} per share.`;
        firmEntries.push({
          id: `ipo-seat-firm-${offering.id}-${toDate}`,
          date: toDate,
          category: "trade",
          summary: text,
          cashDeltaCents: 0,
        });
        notices.push({ date: toDate, kind: "offering", text });
      } else {
        const cIdx = keyClients.findIndex((c) => c.id === dec.bookKey);
        if (cIdx >= 0) {
          const acct = keyClients[cIdx]!;
          const cur = acct.holdings[offering.companyID] ?? {
            shares: 0,
            totalCostBasisCents: 0,
          };
          cur.shares += dec.shares;
          cur.totalCostBasisCents += dec.costCents;
          acct.holdings[offering.companyID] = cur;
          acct.history.unshift({
            id: `ipo-seat-${acct.id}-${offering.id}-${toDate}`,
            date: toDate,
            category: "client",
            summary: `New Issue Seated: ${dec.shares} shares of ${offering.name} placed into client holdings at ${formatMoney(offering.offeringPriceCents)} per share.`,
            cashDeltaCents: 0,
          });
          notices.push({
            date: toDate,
            kind: "offering",
            text: `Client New Issue Seated: ${dec.shares} shares of ${offering.name} now trade on the board.`,
          });
        }
      }
      return dec;
    }

    // 3. Off-roster staged participation (Firm Book alone)
    if (
      offering.populationKind === "offRoster" &&
      dec.bookKey === "firm" &&
      offering.stages
    ) {
      for (const stage of offering.stages) {
        if (
          stage.date <= toDate &&
          !dec.landedStageIds.includes(stage.id)
        ) {
          dec.landedStageIds.push(stage.id);
          if (stage.kind === "fees") {
            firmCashCents += stage.amountCents;
            dec.feesCollectedCents += stage.amountCents;
            const text = `${offering.name} — ${stage.label}: ${formatMoney(stage.amountCents)} credited to firm cash.`;
            firmEntries.push({
              id: `ipo-stage-${offering.id}-${stage.id}`,
              date: stage.date,
              category: "venture",
              summary: text,
              cashDeltaCents: stage.amountCents,
            });
            notices.push({ date: stage.date, kind: "offering", text });
          } else if (stage.kind === "mark") {
            dec.standingValueCents = stage.amountCents;
            notices.push({
              date: stage.date,
              kind: "offering",
              text: `${offering.name} — ${stage.label}: standing valuation set to ${formatMoney(stage.amountCents)}.`,
            });
          } else if (stage.kind === "outcome") {
            firmCashCents += stage.amountCents;
            dec.standingValueCents = stage.amountCents;
            dec.settled = true;
            const text = `${offering.name} — ${stage.label}: ${formatMoney(stage.amountCents)} paid to firm cash.`;
            firmEntries.push({
              id: `ipo-stage-${offering.id}-${stage.id}`,
              date: stage.date,
              category: "venture",
              summary: text,
              cashDeltaCents: stage.amountCents,
            });
            notices.push({ date: stage.date, kind: "offering", text });
          }
        }
      }
    }

    return dec;
  });

  return {
    book: {
      decisions: nextDecisions,
      lastReconciledDate: toDate,
    },
    firmCashCents,
    firmHoldings,
    keyClients,
    firmEntries,
    notices,
  };
}

/* ==================== STAGED VENTURE DESK & LEDGER (Decisions 49–77a) ==================== */

export function getOpenVentureCirculars(
  catalog: VentureCatalogRecord[],
  book: VentureBookState,
  currentDate: string
): VentureCatalogRecord[] {
  const decidedIds = new Set([
    ...book.holdings.map((h) => h.ventureID),
    ...book.passedIds,
  ]);
  return catalog.filter(
    (v) =>
      !decidedIds.has(v.id) &&
      currentDate >= v.offerDate &&
      currentDate < v.closingDate
  );
}

/**
 * Acceptance is a pledge — NO cash moves until the closing calls the commitment.
 * Ventures move Firm Cash alone; client money is never read or touched.
 */
export function decideVentureCatalogCircular(
  data: LoadedEraData,
  state: GameState,
  ventureID: string,
  accept: boolean
): { state: GameState; ok: boolean; message: string } {
  const record = data.ventureCatalog.find((v) => v.id === ventureID);
  if (!record) {
    return { state, ok: false, message: "That venture circular was not found." };
  }

  const alreadyHeld = state.ventureBook.holdings.some(
    (h) => h.ventureID === ventureID
  );
  const alreadyPassed = state.ventureBook.passedIds.includes(ventureID);
  if (alreadyHeld || alreadyPassed) {
    return {
      state,
      ok: false,
      message: "A decision already stands recorded for this venture circular.",
    };
  }

  if (
    state.currentDate < record.offerDate ||
    state.currentDate >= record.closingDate
  ) {
    return {
      state,
      ok: false,
      message: "That venture circular is no longer open for acceptance.",
    };
  }

  if (!accept) {
    const entry: LedgerEntry = {
      id: `vdesk-pass-${ventureID}-${state.currentDate}`,
      date: state.currentDate,
      category: "venture",
      summary: `Passed on venture circular: ${record.title}.`,
      cashDeltaCents: 0,
    };
    return {
      state: {
        ...state,
        history: [entry, ...state.history],
        ventureBook: {
          ...state.ventureBook,
          passedIds: [...state.ventureBook.passedIds, ventureID],
        },
      },
      ok: true,
      message: `Passed on ${record.title}.`,
    };
  }

  // Pledge recorded — zero cash moves until closingDate!
  const newHolding: VentureHoldingRecord = {
    ventureID,
    pledgedDate: state.currentDate,
    closed: false,
    committedCents: record.allottedCents,
    paidCents: 0,
    owingCents: 0,
    landedStageIds: [],
    feesCollectedCents: 0,
    settledOutcomeCents: 0,
    standingValueCents: record.allottedCents,
    settled: false,
    carriedForward: false,
  };

  const entry: LedgerEntry = {
    id: `vdesk-pledge-${ventureID}-${state.currentDate}`,
    date: state.currentDate,
    category: "venture",
    summary: `Accepted participation in ${record.title} (${formatMoney(record.allottedCents)} pledged; closing call on ${formatDateMedium(record.closingDate)}).`,
    cashDeltaCents: 0,
  };

  return {
    state: {
      ...state,
      history: [entry, ...state.history],
      ventureBook: {
        ...state.ventureBook,
        holdings: [...state.ventureBook.holdings, newHolding],
      },
    },
    ok: true,
    message: `Participation pledged in ${record.title}. Commitment of ${formatMoney(record.allottedCents)} will be called at closing on ${formatDateMedium(record.closingDate)}.`,
  };
}

/**
 * Reconciles Venture Desk closings, short-cash owing repayments, and dated stages
 * strictly on Firm Cash alone.
 */
export function reconcileVentureBookStep(
  data: LoadedEraData,
  book: VentureBookState,
  firmCashIn: number,
  fromDate: string,
  toDate: string
): {
  book: VentureBookState;
  firmCashCents: number;
  firmEntries: LedgerEntry[];
  notices: WeekNotice[];
} {
  let firmCashCents = firmCashIn;
  const firmEntries: LedgerEntry[] = [];
  const notices: WeekNotice[] = [];

  // Notify player when new venture circulars arrive on their offerDate
  const decidedIds = new Set([
    ...book.holdings.map((h) => h.ventureID),
    ...book.passedIds,
  ]);
  for (const v of data.ventureCatalog) {
    if (
      !decidedIds.has(v.id) &&
      v.offerDate > fromDate &&
      v.offerDate <= toDate
    ) {
      notices.push({
        date: v.offerDate,
        kind: "venture",
        text: `New Venture Circular on The Venture Desk: ${v.title} (${formatMoney(v.allottedCents)} allotted).`,
      });
    }
  }

  const nextHoldings = book.holdings.map((orig) => {
    const h: VentureHoldingRecord = {
      ...orig,
      landedStageIds: [...orig.landedStageIds],
    };
    const record = data.ventureCatalog.find((v) => v.id === h.ventureID);
    if (!record) return h;

    // 1. Closing call (pays up to available firm cash; any shortfall stands as owingCents)
    if (!h.closed && record.closingDate <= toDate) {
      h.closed = true;
      const payable = Math.max(0, Math.min(firmCashCents, h.committedCents));
      firmCashCents -= payable;
      h.paidCents = payable;
      h.owingCents = h.committedCents - payable;
      const owingNote =
        h.owingCents > 0
          ? ` (${formatMoney(h.owingCents)} remains owing as cash stands.)`
          : "";
      const text = `Venture Closing Call — ${record.title}: paid ${formatMoney(payable)} of ${formatMoney(h.committedCents)} commitment.${owingNote}`;
      firmEntries.push({
        id: `vdesk-close-${record.id}-${record.closingDate}`,
        date: record.closingDate,
        category: "venture",
        summary: text,
        cashDeltaCents: -payable,
      });
      notices.push({ date: record.closingDate, kind: "venture", text });
    }

    // 2. Retry any unpaid owing balance as firm cash stands (no borrowing invented)
    if (h.closed && h.owingCents > 0 && firmCashCents > 0) {
      const repay = Math.min(firmCashCents, h.owingCents);
      firmCashCents -= repay;
      h.paidCents += repay;
      h.owingCents -= repay;
      const text = `Venture Balance Paid — ${record.title}: settled ${formatMoney(repay)} toward unpaid closing call (${formatMoney(h.owingCents)} still owing).`;
      firmEntries.push({
        id: `vdesk-repay-${record.id}-${toDate}`,
        date: toDate,
        category: "venture",
        summary: text,
        cashDeltaCents: -repay,
      });
      notices.push({ date: toDate, kind: "venture", text });
    }

    // 3. Land crossed stages on their dates
    for (const stage of record.stages) {
      if (stage.date <= toDate && !h.landedStageIds.includes(stage.id)) {
        h.landedStageIds.push(stage.id);
        if (stage.kind === "fees") {
          firmCashCents += stage.amountCents;
          h.feesCollectedCents += stage.amountCents;
          const text = `Venture Fees — ${record.title}: ${formatMoney(stage.amountCents)} credited to firm cash (${stage.label}).`;
          firmEntries.push({
            id: `vdesk-stage-${record.id}-${stage.id}`,
            date: stage.date,
            category: "venture",
            summary: text,
            cashDeltaCents: stage.amountCents,
          });
          notices.push({ date: stage.date, kind: "venture", text });
        } else if (stage.kind === "mark") {
          h.standingValueCents = stage.amountCents;
          notices.push({
            date: stage.date,
            kind: "venture",
            text: `Venture Mark — ${record.title}: standing value marked to ${formatMoney(stage.amountCents)}.`,
          });
        } else if (stage.kind === "outcome") {
          firmCashCents += stage.amountCents;
          h.settledOutcomeCents = stage.amountCents;
          h.standingValueCents = stage.amountCents;
          h.settled = true;
          const text = `Venture Outcome Settled — ${record.title}: ${formatMoney(stage.amountCents)} credited to firm cash.`;
          firmEntries.push({
            id: `vdesk-stage-${record.id}-${stage.id}`,
            date: stage.date,
            category: "venture",
            summary: text,
            cashDeltaCents: stage.amountCents,
          });
          notices.push({ date: stage.date, kind: "venture", text });
        } else if (stage.kind === "closing") {
          // A closing at the carried mark (Decision 181): the
          // record closes at the standing it carries, and NO cash
          // moves — no fee, and the instalment cash stands
          // unverified and unbooked to the end. The holding
          // settles as a record, not as a payment: its settled
          // outcome reads zero, and its standing value keeps the
          // carried mark it closed at.
          h.standingValueCents = stage.amountCents;
          h.settled = true;
          const text = `Venture Record Closed — ${record.title}: the record closed at its carried mark of ${formatMoney(stage.amountCents)}. No fee was taken and no cash was booked at the closing.`;
          firmEntries.push({
            id: `vdesk-stage-${record.id}-${stage.id}`,
            date: stage.date,
            category: "venture",
            summary: text,
            cashDeltaCents: 0,
          });
          notices.push({ date: stage.date, kind: "venture", text });
        }
      }
    }

    // 4. Ruling R-3: an open holding whose stages have all landed
    // carries forward at its standing mark. On the chained century
    // (Step 4 — Era Progression) the stages of a carried record
    // keep landing in the eras ahead inside the one book; the flag
    // stands for a record whose stages have run out while the
    // holding stands open, exactly as it stood at Era 1's close.
    if (
      record.carriesIntoNextEra &&
      !h.settled &&
      h.landedStageIds.length >= record.stages.length
    ) {
      h.carriedForward = true;
    }

    return h;
  });

  // Step 5 — Era Close: the lifetime venture totals ride the
  // reconcile as differences of the holdings' own totals, so a fee
  // or an outcome is counted exactly once, on the week it lands,
  // and a Carry On liquidation that later clears the holdings
  // cannot erase what the era already earned.
  const feesBefore = book.holdings.reduce(
    (sum, h) => sum + h.feesCollectedCents,
    0
  );
  const outcomesBefore = book.holdings.reduce(
    (sum, h) => sum + (h.settled ? h.settledOutcomeCents : 0),
    0
  );
  const feesAfter = nextHoldings.reduce(
    (sum, h) => sum + h.feesCollectedCents,
    0
  );
  const outcomesAfter = nextHoldings.reduce(
    (sum, h) => sum + (h.settled ? h.settledOutcomeCents : 0),
    0
  );

  return {
    book: {
      ...book,
      holdings: nextHoldings,
      lastReconciledDate: toDate,
      cumulativeFeesCollectedCents:
        (book.cumulativeFeesCollectedCents ?? 0) + (feesAfter - feesBefore),
      cumulativeOutcomesSettledCents:
        (book.cumulativeOutcomesSettledCents ?? 0) +
        (outcomesAfter - outcomesBefore),
    },
    firmCashCents,
    firmEntries,
    notices,
  };
}

/* ==================== VENTURE LEDGER DERIVATIONS (Decision 77a, Mockup 32) ==================== */

export function getVentureSettledInCashCents(h: VentureHoldingRecord): number {
  return h.feesCollectedCents + (h.settled ? h.settledOutcomeCents : 0);
}

export function getVentureStageReachedLabel(
  record: VentureCatalogRecord,
  h: VentureHoldingRecord
): string {
  if (!h.closed) return "Not Yet Closed";
  if (h.settled) return "Settled";
  if (h.carriedForward) return `Carried into Era ${record.era + 1}`;
  const landed = record.stages.filter((s) => h.landedStageIds.includes(s.id));
  if (landed.length === 0) return "Closed · Awaiting Fees";
  return landed[landed.length - 1]!.label;
}

export function getVentureNextStageLabel(
  record: VentureCatalogRecord,
  h: VentureHoldingRecord
): string {
  if (h.settled) return "Complete";
  if (h.carriedForward) return `Resolution in Era ${record.era + 1}`;
  const next = record.stages.find((s) => !h.landedStageIds.includes(s.id));
  if (!next)
    return record.carriesIntoNextEra
      ? `Carried into Era ${record.era + 1}`
      : "Complete";
  return next.label;
}

export function getVentureLedgerTotals(book: VentureBookState): {
  totalCommittedCents: number;
  totalSettledInCashCents: number;
  totalStandingValueCents: number;
  totalOwingCents: number;
} {
  let totalCommittedCents = 0;
  let totalSettledInCashCents = 0;
  let totalStandingValueCents = 0;
  let totalOwingCents = 0;

  for (const h of book.holdings) {
    totalCommittedCents += h.committedCents;
    totalSettledInCashCents += getVentureSettledInCashCents(h);
    totalStandingValueCents += h.standingValueCents;
    totalOwingCents += h.owingCents;
  }

  return {
    totalCommittedCents,
    totalSettledInCashCents,
    totalStandingValueCents,
    totalOwingCents,
  };
}

/**
 * Returns holdings sorted in closing-date order for the Venture Ledger book of record
 * without altering the desk's taken-order list (Mockup 32 / Decision 77a).
 */
export function getVentureLedgerRowsInClosingOrder(
  catalog: VentureCatalogRecord[],
  book: VentureBookState
): Array<{ holding: VentureHoldingRecord; record: VentureCatalogRecord }> {
  const rows: Array<{
    holding: VentureHoldingRecord;
    record: VentureCatalogRecord;
  }> = [];
  for (const holding of book.holdings) {
    const record = catalog.find((v) => v.id === holding.ventureID);
    if (record) rows.push({ holding, record });
  }
  rows.sort((a, b) => a.record.closingDate.localeCompare(b.record.closingDate));
  return rows;
}
