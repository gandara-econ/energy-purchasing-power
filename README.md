# Energy Prices and US Household Purchasing Power

**Question:** How do energy price shocks pass through to US household real purchasing power?

## Approach
A physical pass-through framing rather than a price-forecasting model:
energy price shock → CPI pass-through → real disposable income.
National/aggregate, monthly data, 1959–2026. All data from FRED.

## Finding (Phase 1)
Energy price changes are **moderately and negatively** associated with changes
in real disposable income (contemporaneous correlation **−0.35**). The relationship
is **strongest at lag 0 and decays with lag** — the purchasing-power hit is
immediate, not delayed. This immediacy is consistent with *mechanical* pass-through:
energy sits inside the CPI used to deflate nominal income, so an energy spike lowers
real income the same month partly by construction. The −0.35 is therefore best read
as an **upper bound** on any behavioral effect, not a clean causal estimate.

## Data (FRED, monthly)
- `CPIENGSL` — CPI: Energy (shock measure)
- `CPIAUCSL` — CPI: All Items (deflator)
- `CPILFESL` — CPI: Core (ex food & energy)
- `DSPIC96` — Real Disposable Personal Income (endpoint)

## Structure
- `data/raw/` — FRED CSVs
- `01-data-prep/` — assembly, indexing, YoY, quantification
- `output/figures/` — figures
- `data/processed/` — assembled dataset (local; regenerable)

## Reproduce
Open the `.Rproj`, then:
```r
source(here::here("01-data-prep/01-data-prep.R"))
```

## Environment
R 4.6.1, tidyverse, `here()`. Linux Mint.