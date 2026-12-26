# Stocks Dynasty — Era 1 Requirements

## Required Era 1 Playable Loop

1. **Title Screen:** Negative Line Crown logo, brand navy/brass/Source Serif 4 treatment, Found Your Firm, and Continue Saved Firm.
2. **Founding:** Firm name, simplified modular Head Broker creator whose choices visibly change the broker figure on Founding and in the Office, Assistant choice (Mabel Finch, Elias Reed, Clara Bell), and Starting Tiers: Classroom ($25,000), Standard ($14,000), Hardcore ($14,000).
3. **One-Screen Era 1 Office:** Painted 1920s room on a single desktop screen with no scrolling columns below the scene; Quotation Board showing prices only inside the painted chalkboard; right-wall Calendar (not on the shelf) advancing time; period clock; desk objects; Assistant; Firm Name; and Cash. No large "Stocks Dynasty" banner inside the office.
4. **The Morning Paper:** Opens each new week with date, era-voiced headline and body from `news-deck-trial-era1.json`, market state, pack events, and weekly floor notices.
5. **Trading:** Buy and sell currently listed Era 1 pack companies at current Saturday close in eighths (`⅛ ¼ ⅜ ½ ⅝ ¾ ⅞`), applying the 1924–1937 NYSE fixed commission schedule ($1.00 minimum), settling in integer cents with round-half-up on the whole transaction.
6. **Advance Time:** Right-wall Calendar advances one week at a time (primary control), plus a Weekly / Monthly Step speed toggle (`02-DATA-FORMAT.md` fast speed) that steps every intermediate Saturday internally and pauses on pack market events (such as October 26, 1929). Pays $10 weekly broker salary and applies all cash dividends, stock dividends, splits, and delistings on their exact dates.
7. **Firm Ledger:** Cash, marked-to-market holdings with average cost basis and unrealized gain/loss, settled history, and segregated Client Account tab.
8. **Strict Era Truth:** No future companies before `listingDate`, no post-delisting quotes, no future news or company descriptions (`asOf <= currentDate`), no price interpolation or invented quotes.

## Extra Credit Included

- **Key Client (Arthur Pendelton):** Strictly segregated client cash and holdings, patience tracking, dated desk order slips earning fixed brokerage commission for the firm.
- **Venture Circular:** Dated 1926 off-market syndicate offering on the desk tray (take or pass, staged resolution, never pre-owned at founding).
- **1927 Technology Beat:** Trans-Lux Daylight Ticker Projector unlocks in 1927 and visibly projects an illuminated scrolling quotation band across the office wall.
- **October–November 1929 Crash Beat:** Stormy PixiJS lighting and rain shift, "Tape Running Late" warning, Extra Edition Morning Paper, urgent audio cues, and rattled Assistant dialogue.
- **Save and Continue:** Persistent `localStorage` save across browser reloads.
- **Character Life & Period Audio:** Distinct Assistant commentary (zero contractions) and toggleable Web Audio SFX.
- **Accessibility:** WCAG 2.2 AA contrast, keyboard navigation, ARIA roles/labels, reduced-motion support, and symbols paired with color.
