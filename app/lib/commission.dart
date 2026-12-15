// Stocks Dynasty — the firm's commission rate: the fixed
// schedule's last form, and the negotiated rate card that
// succeeds it on May Day.
//
// Decision 92 (Gregory, Dec 7, 2026) rules the real NYSE
// fixed commission schedule, negotiated from May 1, 1975.
// Decision 133 (Gregory, Dec 14, 2026) confirms the May
// Day figures as the working figures, on
// ERA5-FIXTURE-PRICES-2026-12-14-v1, Section 5: the fixed
// schedule's last form — the revision of November 19,
// 1974, in force through April 30, 1975 — is charged
// entire through that date (its April 1975 effective
// averages standing at 1.73 percent of principal for
// individuals and 0.84 percent for institutions, its
// per-100-share figures documented by stock price). From
// May 1, 1975, fixed minimums end under SEC Rule 19b-3
// and rates are negotiated: the desk form the evidence
// supports (the fixture research, Section 5.5) is a rate
// the player sets against the old schedule as its
// measure, inside the documented range — the discount
// floor at 40 to 60 percent below the schedule, where
// the discount rivals stand; the full-service ceiling at
// the schedule and up to about a fifth above it on small
// orders; valued-customer negotiation reaching about a
// third below inside the same range. A point inside the
// range is TUNING under this label, as Decision 133
// records.
//
// The rate standing lives in the household
// (HouseState.commissionRatePercent, lib/house_state
// .dart); this file is the one computation every
// commission the house charges reads: the firm's own
// ticket, the client fills, and the Options Desk's T-3
// alike. The engine's schedule stands untouched beneath
// it — the engine charges the schedule on the firm's own
// fills, and the floor settles the negotiated difference
// against the firm's cash at the fill, so the engine and
// its Swift oracle keep one behavior and the negotiated
// rate stands entire in the app layer, where the desk's
// other money of this kind stands.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'house_state.dart';

/// The first morning of negotiated rates: May 1, 1975 —
/// May Day (Decision 133). Before this morning the fixed
/// schedule is the rate, entire.
const GameDate kNegotiatedRatesFrom = GameDate(year: 1975, month: 5, day: 1);

/// Whether negotiated rates stand on [date]: on or after
/// May 1, 1975.
bool negotiatedRatesStanding(GameDate date) =>
    date.compareTo(kNegotiatedRatesFrom) >= 0;

/// TUNING — the documented range's ends, as percents of
/// the old schedule (Decision 133): the floor at 40, the
/// discount floor's shallow end (60 percent below the
/// schedule is the deepest documented discount stand; the
/// range the player may set runs from 40 percent of the
/// schedule), and the ceiling at 120, the full-service
/// stand of about a fifth above the schedule on small
/// orders. The record documents the range's shape; the
/// exact ends the desk offers are the desk's tuning,
/// stated here and on the rate card's face.
const int kCommissionRateFloorPercent = 40;
const int kCommissionRateCeilingPercent = 120;

/// The commission the house charges on one order, in
/// cents: the engine schedule's figure, read through the
/// house's rate standing where negotiated rates stand.
/// Before May Day the schedule's figure stands entire;
/// from May Day the figure is the schedule's figure at
/// the house's standing percent, settled round-half-up to
/// the cent — the house's own settlement habit.
int houseCommissionCentsOn({
  required CommissionSchedule schedule,
  required HouseState? house,
  required GameDate date,
  required PriceEighths priceEighths,
  required int shares,
}) {
  final int scheduled = schedule.commissionCentsOn(
    date,
    priceEighths: priceEighths,
    shares: shares,
  );
  if (!negotiatedRatesStanding(date)) {
    return scheduled;
  }
  final int percent = house?.commissionRatePercent ?? 100;
  if (percent == 100) {
    return scheduled;
  }
  return (scheduled * percent + 50) ~/ 100;
}

/// The negotiated figure at a stated percent, for the
/// Options Desk's T-3 (lib/options.dart), whose workings
/// carry the percent rather than the household: the same
/// computation, at the one choice point.
int negotiatedCommissionCents({
  required int scheduledCents,
  required GameDate date,
  required int ratePercent,
}) {
  if (!negotiatedRatesStanding(date) || ratePercent == 100) {
    return scheduledCents;
  }
  return (scheduledCents * ratePercent + 50) ~/ 100;
}
