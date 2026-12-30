export type SurfaceId =
  | "trade"
  | "ledger"
  | "clients"
  | "newIssues"
  | "ticker"
  | "catalog"
  | "tray"
  | "paper"
  | "calendar"
  | "assistant"
  | "encyclopedia"
  | "exit";

export type OfficeHotspotId =
  | "paper"
  | "phone"
  | "ledger"
  | "trade"
  | "syndicate"
  | "tray"
  | "ticker"
  | "catalog"
  | "directory"
  | "calendar"
  | "assistant"
  | "chalkboard"
  | "encyclopedia"
  | "exitDoor"
  | null;

export interface HotspotRect {
  id: Exclude<OfficeHotspotId, null>;
  surface: SurfaceId;
  label: string;
  helpLine: string;
  shortcut?: string;
  /** Normalized 0..1 coordinates inside the logical 16:9 office stage */
  x: number;
  y: number;
  w: number;
  h: number;
  minEra?: number;
  maxEra?: number;
  requiredNodeId?: string;
}

export interface RoomLayoutConfig {
  buildingId: "street-1926" | "midcentury-1963" | "highrise-2000";
  buildingLabel: string;
  eras: number[];
  stageWidth: number;
  stageHeight: number;
  basePaintingPattern: string;
  boardBounds: {
    x: number;
    y: number;
    w: number;
    h: number;
    /** The board's measure in names: eight as the board stands (Gregory's ruling, Dec 29, 2026, superseding the settled drawing's twelve). Read by the office board's seating (engine/deskScreens.ts), which the remedy test pins to the engine's own cap. */
    maxRows: 8;
    skewDeg: number;
  };
  /** The board as it stands with A Larger Quotations Board held: the larger slate in the room itself — wider and taller on the wall — carrying fourteen names. */
  boardBoundsEnlarged: {
    x: number;
    y: number;
    w: number;
    h: number;
    maxRows: 14;
    skewDeg: number;
  };
  transLuxBounds: { x: number; y: number; w: number; h: number; lines: 2 | 3 };
  calendarBounds: {
    x: number;
    y: number;
    w: number;
    h: number;
    skewDeg: number;
  };
  clockCenter: { x: number; y: number; radius: number };
  windowBounds: { x: number; y: number; w: number; h: number };
  doorGlassBounds: { x: number; y: number; w: number; h: number };
  directoryBounds: { x: number; y: number; w: number; h: number };
  lampCenter: { x: number; y: number };
  tickerDomeCenter: { x: number; y: number };
  deskHorizonY: number;
  assistantAnchor: { x: number; y: number; height: number; facing: "desk" };
  hotspots: HotspotRect[];
}

export const ERA1_ROOM_LAYOUT: RoomLayoutConfig = {
  buildingId: "street-1926",
  buildingLabel: "Building 1 · Street-Level Brokerage Office",
  eras: [1, 2, 3],
  stageWidth: 1280,
  stageHeight: 720,
  basePaintingPattern: "./art/office-era1.png",
  // Straight-on 0-degree flat slate chalkboard (strictly clear of the brass ticker dome on the left)
  boardBounds: {
    x: 0.382,
    y: 0.156,
    w: 0.334,
    h: 0.368,
    maxRows: 8,
    skewDeg: 0,
  },
  // The enlarged slate (A Larger Quotations Board held): grown
  // down the wall and a hand's breadth wider, clear of the
  // calendar on the right and the dome on the left, its foot
  // still above the desk horizon.
  boardBoundsEnlarged: {
    x: 0.357,
    y: 0.146,
    w: 0.379,
    h: 0.452,
    maxRows: 14,
    skewDeg: 0,
  },
  // Hidden on plain 1926 plaster until the 1927 Trans-Lux fixture is purchased
  transLuxBounds: {
    x: 0.312,
    y: 0.026,
    w: 0.412,
    h: 0.104,
    lines: 2,
  },
  // Straight-on 0-degree upright red-top tear-off wall calendar
  calendarBounds: {
    x: 0.743,
    y: 0.268,
    w: 0.081,
    h: 0.208,
    skewDeg: 0,
  },
  // Roman IIII round brass wall clock
  clockCenter: {
    x: 0.7835,
    y: 0.154,
    radius: 0.038,
  },
  // Tall right-side multi-pane Wall Street window for PixiJS weather & 1929 storm rain mask
  windowBounds: {
    x: 0.844,
    y: 0.028,
    w: 0.144,
    h: 0.532,
  },
  // Frosted upper glass panes of the Office Entrance Door
  doorGlassBounds: {
    x: 0.032,
    y: 0.162,
    w: 0.101,
    h: 0.262,
  },
  // Upright wooden Staff Directory pin-card board beside the door
  directoryBounds: {
    x: 0.183,
    y: 0.158,
    w: 0.041,
    h: 0.186,
  },
  // Foreground green banker's lamp glow anchor
  lampCenter: {
    x: 0.324,
    y: 0.715,
  },
  // Brass glass-dome Edison Stock Ticker mechanical pulse anchor
  tickerDomeCenter: {
    x: 0.342,
    y: 0.4,
  },
  // Top rear edge of foreground mahogany desk (clips dynamic L3 Assistant behind the desk)
  deskHorizonY: 0.732,
  // Dynamic standing Assistant (L3) beside the right Wall Street window, clear of calendar & tray
  assistantAnchor: {
    x: 0.906,
    y: 0.735,
    height: 0.47,
    facing: "desk",
  },
  hotspots: [
    {
      id: "exitDoor",
      surface: "exit",
      label: "Office Door",
      helpLine:
        "Save and return to the Title Screen, or quit to the menu without saving this session.",
      shortcut: "Esc",
      x: 0.008,
      y: 0.098,
      w: 0.152,
      h: 0.642,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "directory",
      surface: "ledger",
      label: "Staff Directory",
      helpLine:
        "Current founding roster on the office directory. Open the Firm Ledger to review payroll and standing.",
      x: 0.171,
      y: 0.125,
      w: 0.062,
      h: 0.242,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "catalog",
      surface: "catalog",
      label: "Supply Catalog",
      helpLine:
        "Browse the Wall Street equipment catalog to purchase office fixtures such as the 1927 Trans-Lux projector.",
      shortcut: "5",
      x: 0.182,
      y: 0.365,
      w: 0.092,
      h: 0.168,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "encyclopedia",
      surface: "encyclopedia",
      label: "Encyclopedia",
      helpLine:
        "Browse Era 1 financial terms from A to Z or search definitions. Reading never advances the clock.",
      shortcut: "9",
      x: 0.156,
      y: 0.54,
      w: 0.138,
      h: 0.168,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "ticker",
      surface: "ticker",
      label: "Stock Ticker",
      helpLine:
        "Inspect the live Edison glass-dome paper tape, weekly price movers, and Exchange wire speed.",
      shortcut: "6",
      x: 0.296,
      y: 0.275,
      w: 0.088,
      h: 0.388,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "chalkboard",
      surface: "trade",
      label: "Quotations Board",
      helpLine:
        "Live Saturday closing quotations in fractional eighths. Select any issue to open the Trading Floor.",
      shortcut: "1",
      x: 0.382,
      y: 0.156,
      w: 0.334,
      h: 0.368,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "calendar",
      surface: "calendar",
      label: "Wall Calendar",
      helpLine:
        "Advance one Saturday or step to month end. Monthly stepping pauses automatically on major market events.",
      shortcut: "W",
      x: 0.743,
      y: 0.268,
      w: 0.081,
      h: 0.208,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "assistant",
      surface: "assistant",
      label: "Assistant",
      helpLine:
        "Speak with your assistant for live desk priorities, weekly status, and guided office reference.",
      shortcut: "A",
      x: 0.834,
      y: 0.262,
      w: 0.146,
      h: 0.415,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "paper",
      surface: "paper",
      label: "Morning Paper",
      helpLine:
        "Read verified Wall Street dispatches, Exchange bulletins, and weekly wire notices.",
      shortcut: "N",
      x: 0.01,
      y: 0.752,
      w: 0.16,
      h: 0.142,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "phone",
      surface: "clients",
      label: "Client Book",
      helpLine:
        "Open The Client Book to manage segregated key-client accounts, signed order slips, and the Pooled Book.",
      shortcut: "3",
      x: 0.174,
      y: 0.716,
      w: 0.112,
      h: 0.164,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "ledger",
      surface: "ledger",
      label: "Firm Ledger",
      helpLine:
        "Review house cash, listed holdings, dividends collected, cash journal entries, and era standing.",
      shortcut: "2",
      x: 0.366,
      y: 0.742,
      w: 0.244,
      h: 0.15,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "trade",
      surface: "trade",
      label: "Order Pad",
      helpLine:
        "Execute whole-share purchases or sales for the house account under 1924 to 1937 fixed Exchange commissions.",
      shortcut: "1",
      x: 0.646,
      y: 0.75,
      w: 0.075,
      h: 0.138,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "syndicate",
      surface: "newIssues",
      label: "New Issues & Ventures",
      helpLine:
        "Open The New Issues Desk, The Venture Desk, and The Venture Ledger for IPO allotments and private syndicate circulars.",
      shortcut: "4",
      x: 0.722,
      y: 0.744,
      w: 0.112,
      h: 0.142,
      minEra: 1,
      maxEra: 3,
    },
    {
      id: "tray",
      surface: "tray",
      label: "Message Tray",
      helpLine:
        "Glance at signed key-client orders and open underwriting circulars, then settle each at its own desk.",
      shortcut: "8",
      x: 0.838,
      y: 0.688,
      w: 0.146,
      h: 0.198,
      minEra: 1,
      maxEra: 3,
    },
  ],
};

export function getRoomLayoutForEra(_era: number): RoomLayoutConfig {
  return ERA1_ROOM_LAYOUT;
}

/**
 * The board's bounds as the room stands this morning: the
 * enlarged slate where the enlargement is held, the standing
 * slate where it is not. The returned bounds carry the
 * board's measure (maxRows) with them, so the surface that
 * draws the board and the law that seats its names read one
 * field and cannot drift apart.
 */
export function boardBoundsFor(
  layout: RoomLayoutConfig,
  enlarged: boolean
): RoomLayoutConfig["boardBounds"] | RoomLayoutConfig["boardBoundsEnlarged"] {
  return enlarged ? layout.boardBoundsEnlarged : layout.boardBounds;
}

export function getHotspotById(
  layout: RoomLayoutConfig,
  id: OfficeHotspotId
): HotspotRect | null {
  if (!id) return null;
  return layout.hotspots.find((h) => h.id === id) ?? null;
}
