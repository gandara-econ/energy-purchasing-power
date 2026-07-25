# =============================================================
# Energy Prices and US Household Purchasing Power
# Phase 1: Data Assembly
#
# Loads four monthly FRED series, joins them into one aligned
# table spanning the common window (1959–present), and saves
# the assembled dataset for downstream phases.
#
# Author: Erik Gandara
# =============================================================

# --- Setup ---
library(tidyverse)
library(here)

# --- Load raw FRED series (monthly CSVs from data/raw) ---
cpi_all     <- read_csv(here("data/raw/CPIAUCSL.csv"))  # CPI: all items
cpi_energy  <- read_csv(here("data/raw/CPIENGSL.csv"))  # CPI: energy
cpi_core    <- read_csv(here("data/raw/CPILFESL.csv"))  # CPI: core (ex food & energy)
real_income <- read_csv(here("data/raw/DSPIC96.csv"))   # Real disposable personal income

# --- Join into one aligned table, clean column names ---
# inner_join keeps only dates present in all four series,
# trimming automatically to the common 1959–present window.
combined <- cpi_all |>
  rename(cpi = CPIAUCSL) |>
  inner_join(cpi_energy, by = "observation_date") |>
  rename(energy = CPIENGSL) |>
  inner_join(cpi_core, by = "observation_date") |>
  rename(core_cpi = CPILFESL) |>
  inner_join(real_income, by = "observation_date") |>
  rename(real_income = DSPIC96)

# --- Inspect ---
head(combined)
tail(combined)

# --- Save assembled dataset ---
write_csv(combined, here("data/processed/combined.csv"))


# --- Compute 1970 base-year averages for indexing ---
base_values <- combined |>
  filter(year(observation_date) == 1970) |>
  summarise(
    cpi_base         = mean(cpi),
    energy_base      = mean(energy),
    core_cpi_base    = mean(core_cpi),
    real_income_base = mean(real_income)
  )

base_values


# --- Index all series to 1970 = 100 ---
indexed <- combined |>
  mutate(
    cpi_idx         = cpi         / base_values$cpi_base         * 100,
    energy_idx      = energy      / base_values$energy_base      * 100,
    core_cpi_idx    = core_cpi    / base_values$core_cpi_base    * 100,
    real_income_idx = real_income / base_values$real_income_base * 100
  )

indexed |> select(observation_date, ends_with("_idx")) |> tail()


# --- Reshape indexed series to long format for plotting ---
plot_data <- indexed |>
  select(observation_date, ends_with("_idx")) |>
  pivot_longer(
    cols = ends_with("_idx"),
    names_to = "series",
    values_to = "value"
  )

plot_data


# --- Plot 1 (context): all four series indexed to 1970 = 100 ---
# WHAT THIS SHOWS: Long-run relative divergence in levels. Energy
# prices have outpaced general inflation since 1970 (energy ~1328
# vs CPI ~860 by 2026), headline and core CPI track each other
# closely (energy volatility averages out of the sustained price
# level), and real disposable income has grown but lagged both
# price indices.
#
# WHY WE MOVE ON: This is a LEVELS view — cumulative totals since
# 1970. Over six decades every series trends upward, and that
# shared trend visually dominates the chart. The energy-shock ->
# purchasing-power relationship this project studies is a SHORT-TERM
# CHANGE (energy spikes over months; real income dips in response),
# which is invisible under the long-run trend. Levels can show the
# landscape but not the mechanism. The shock signal lives in
# year-over-year percent CHANGE (Plot 2), not in levels.
# Retained as a background/context exhibit, not the headline.
ggplot(plot_data, aes(x = observation_date, y = value, color = series)) +
  geom_line() +
  labs(
    title = "Energy Prices vs. Prices and Purchasing Power (1970 = 100)",
    subtitle = "US, monthly, 1959–2026",
    x = NULL,
    y = "Index (1970 = 100)",
    color = "Series"
  ) +
  theme_minimal()


# --- Year-over-year percent change (shock view) ---
yoy_data <- combined |>
  arrange(observation_date) |>
  mutate(
    energy_yoy      = (energy      / lag(energy, 12)      - 1) * 100,
    cpi_yoy         = (cpi         / lag(cpi, 12)         - 1) * 100,
    core_cpi_yoy    = (core_cpi    / lag(core_cpi, 12)    - 1) * 100,
    real_income_yoy = (real_income / lag(real_income, 12) - 1) * 100
  )


# --- Plot 2 (keeper): energy vs. real income, year-over-year ---
# The core question: do energy price spikes coincide with
# purchasing-power (real income) dips?
plot_b <- yoy_data |>
  select(observation_date, energy_yoy, real_income_yoy) |>
  pivot_longer(cols = c(energy_yoy, real_income_yoy),
               names_to = "series", values_to = "value")

ggplot(plot_b, aes(x = observation_date, y = value, color = series)) +
  geom_line() +
  geom_hline(yintercept = 0, linewidth = 0.3) +
  scale_color_manual(
    values = c(energy_yoy = "#00BFC4", real_income_yoy = "#C77CFF"),
    labels = c("Energy prices", "Real disposable income")
  ) +
  labs(
    title = "Energy Price Shocks and Household Purchasing Power",
    subtitle = "Year-over-year % change, US, 1960–2026",
    x = NULL, y = "% change (year-over-year)", color = NULL
  ) +
  theme_minimal()


# --- Quantify: contemporaneous correlation ---
cor(yoy_data$energy_yoy, yoy_data$real_income_yoy,
    use = "complete.obs")

# --- Quantify: correlation at lags 0–6 months ---
# Does an energy shock hit real income with a delay?
sapply(0:6, function(k) {
  cor(yoy_data$energy_yoy,
      lag(yoy_data$real_income_yoy, k),
      use = "complete.obs")
})

# --- Quantification results & Phase 1 finding ---
# Contemporaneous correlation (energy yoy vs real-income yoy): -0.35
# Lagged correlations (lag 0–6 months): monotonically WEAKENING
#   0: -0.35, 1: -0.32, 2: -0.29, 3: -0.26, 4: -0.23, 5: -0.21, 6: -0.18
#
# FINDING: Energy price changes are moderately, negatively, and
# CONTEMPORANEOUSLY associated with changes in real disposable
# income. The relationship is strongest at lag 0 and decays with
# lag — i.e. the purchasing-power hit is immediate, not delayed.
#
# INTERPRETATION & CAVEAT: The immediacy is consistent with
# MECHANICAL pass-through — energy sits inside the CPI used to
# deflate nominal income, so an energy spike lowers real income
# the same month partly by construction. Thus -0.35 is best read
# as an UPPER bound on any genuine behavioral effect, not a clean
# causal estimate. Real income's largest swings (e.g. 2020–21) are
# fiscal, not energy-driven — an omitted-variable reminder.
#
# Phase 1 = descriptive association established. Isolating the
# behavioral (non-mechanical) effect would require deflating income
# by CORE CPI (ex-energy) or controlling for fiscal shocks — noted
# as a possible Phase 2, not built here.

# --- Save Phase 1 keeper figure ---
ggsave(
  here("output/figures/energy_vs_purchasing_power_yoy.png"),
  width = 10, height = 6, dpi = 300
)