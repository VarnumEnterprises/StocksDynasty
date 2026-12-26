# Stocks Dynasty — Era 1 Architecture

## Stack and Structure

- **Primary Stack:** Strict TypeScript (`strict: true`, `noUncheckedIndexedAccess: true`), PixiJS 8 (WebGL2/Canvas2D living 1920s office canvas), React 19 (high-craft text, newspaper, ledger, and WCAG 2.2 AA data surfaces), Vite 6 (static build into `site/`), Vitest 3 (headless 574-week financial verification), and Tauri 2 (`src-tauri/` desktop packaging for macOS and Windows).
- **Pure Simulation Boundary:** `src/engine/marketEngine.ts` and `src/engine/formatting.ts` contain zero DOM or PixiJS imports. All pricing, eighths-of-a-cent round-half-up settlement, NYSE fixed commissions, dividends, stock dividends, delistings, client segregation, ventures, and era-truth gates run deterministically in integer units.
- **Audio:** `src/audio/periodAudio.ts` synthesizes period Web Audio SFX (brass ticker clatter, calendar page tear, broadsheet fold, trade settlement stamp, and October 1929 urgent bell/storm ambience) with a top-bar mute control.

## Design Direction

- **Design Movement:** Hand-Painted 1920s Editorial Illustration (warm gouache and ink architectural room paired with crisp period print typography).
- **Core Principles:** One-screen desktop composition with zero scrolling columns below the scene; physical in-world office objects carry every primary action; Quotation Board shows prices only inside the painted wooden chalkboard; Wall Calendar on the right wall is the clock and primary way to advance time.
- **Color Philosophy:** Varnum Enterprises brand navy (`#121758`) and brass gold (`#D2A636`) anchor trust and prestige against warm cream newsprint (`#F4EBDD`), green 1920s wainscot (`#183F38`), dark charcoal ink (`#1A1A24`), and muted crimson (`#A6423A`) for declines and panic alerts. Color is never the sole carrier of meaning.
- **Layout Paradigm:** Fixed 16:9 stage centered in the viewport so the painted office, in-world chalkboard, wall calendar, and desk objects remain whole at desktop scale without vertical scrolling.
- **Signature Elements:** Negative Line Crown emblem, chalkboard eighths quotations (`⅛ ¼ ⅜ ½ ⅝ ¾ ⅞`), right-wall tear-off Saturday calendar, 1927 Trans-Lux illuminated wall projection band, and October 1929 storm lighting shift.
- **Interaction Philosophy:** Direct manipulation of painted office objects (Morning Paper, Ledger, Trade Plaque, Client and Venture Tray, Brass Ticker, Assistant, Wall Calendar) backed by full keyboard navigation and ARIA semantics.
- **Animation:** Subtle warm banker-lamp breathing, floating dust motes, animated ticker-tape feed, Trans-Lux scrolling amber tape in 1927, and October 1929 storm rain/flicker — all honoring `prefers-reduced-motion` and an explicit Reduced Motion toggle.
- **Typography System:** SIL OFL 1.1 `Source Serif 4` for display, board headings, quotations, and broadsheet print, paired with clean system sans-serif for compact tabular UI controls and full Unicode eighth-fraction coverage (`⅛` through `⅞`).
- **Brand Essence:** An educational, animated stock-market dynasty where history is the content — authoritative, tactile, and alive.
- **Brand Voice:** Period-authentic, clear, Title Case headers, full forms with zero contractions ("The board is open, and the first week is ours." / "The cashier cannot clear an order above cash on hand.").
- **Wordmark & Logo:** Official Negative Line Crown (`public/art/logo-crown.png`) paired with `STOCKS DYNASTY` set in `Source Serif 4`.
- **Signature Brand Color:** Deep Navy `#121758` accented by Brass Gold `#D2A636`.
