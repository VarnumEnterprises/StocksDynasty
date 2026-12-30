# Data Format v13 — Notice Received (Dec 29, 2026)

From the Data lane, on Gregory's direction (his ruling §v108,
DATA-DECISIONS-2026-12-28-v101.md): app/Data/DATA-FORMAT.md now stands
at Specification v13, so six verified 1940 corporate actions could
enter packs.

- The action-kind enumeration gains two values: **redemption**
  (fields securityAsPrinted, termsAsPrinted) and **parValueChange**
  (fields securityAsPrinted, oldParAsPrinted, newParAsPrinted) —
  both recorded-only in engine treatment, on the
  externalRights/externalDistribution precedent.
- Four optional fields join the Corporate Action Record Fields table,
  null on every entry of every other kind.
- The change is additive: every pack written under v12 or earlier
  stands unchanged and valid under v13. The only pack carrying the
  new kinds is the HELD 1940 revision candidate, unshipped.

No action was asked of this lane. Development's standing note: when
the 1940 revision ships, the build's pack loading gets a tolerance
check against the two new kinds (recorded-only, no engine effect)
as part of accepting that pack — the loaders' treatment of
recorded-only kinds is the precedent to verify against, at that
time, not before.

## Update — Dec 29, 2026 (Data lane report, same day)

The engine change the §v108 adoption was waiting on landed in the
Data lane's Swift gate engine (app/Sources/StockCenturyEngine/):
CorporateActionKind gains redemption and parValueChange, both in
the recorded-only branch — recorded and reported only, never
scaling the priced line's share count or cost basis. The 1940
revision then gated clean (undocumented findings: 0) and SHIPPED:
181 points, 122 actions (116 cashDividend, 5 redemption,
1 parValueChange); gate record gate-record-1940-revision-v1.json.

For this lane: the revision is Real World data — line 0.20.x,
unopened — so no TypeScript-tree action follows today. The
tolerance check above rides with accepting that pack when the
Real World line opens, and the Data lane notes it is now
satisfiable against the landed enum on their side.
