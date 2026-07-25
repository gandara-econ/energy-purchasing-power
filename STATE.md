# PROJECT STATE — Energy Prices and Household Purchasing Power

**Last updated:** 2026-07-25
**Current phase:** Phase 1 complete. Phase 2 optional/undecided.
**One-line goal:** Quantify how energy price shocks pass through to US household real purchasing power.

## Where things stand right now
- Phase 1 fully built, sourced clean, committed. Finding established.
- Project may stop here; Phase 1 stands as a complete deliverable.

## Done (stable, don't revisit)
- Data assembly: 4 FRED series joined to combined table (1959–2026), saved to processed.
- Indexed-levels chart (1970=100, context), YoY shock charts.
- Quantification: contemporaneous corr −0.35; lagged corr decays monotonically (immediate effect).

## Key decisions made (and why)
- **Endpoint = real disposable income, not GDP:** closer to mechanism, less reverse causality, more legible.
- **1970 base for indexing:** captures oil-shock era, avoids trend-domination of 1959 / amputation of 2000.
- **YoY % change over levels:** shock signal lives in changes, not cumulative levels.
- **Finding framed as upper bound:** deflator circularity means part of −0.35 is mechanical, not behavioral.

## Open questions / unresolved
- Whether to do Phase 2 at all.
- If yes: isolate behavioral effect by deflating income with core CPI (ex-energy), or control for fiscal shocks (2020–21 income spikes are fiscal, not energy).

## Immediate next steps
1. (If continuing) Deflate real income by core CPI to strip mechanical pass-through.
2. Otherwise: project is complete as a Phase 1 deliverable.

## Reference
**Repo:** github.com/gandara-econ/energy-purchasing-power
**Data:** FRED — CPIENGSL, CPIAUCSL, CPILFESL, DSPIC96 (all monthly, in data/raw/)
**Key file:** 01-data-prep/01-data-prep.R

## Scope guard
Does NOT include: GDP modeling, recession prediction, consumption behavior, distributional/by-quintile effects (v2).
Scope creep signal: if regressing against GDP or splitting by income group, stop.