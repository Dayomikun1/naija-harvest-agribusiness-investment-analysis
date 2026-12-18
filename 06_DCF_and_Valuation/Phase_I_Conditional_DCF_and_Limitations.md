# Phase I — Conditional DCF valuation and investment feasibility note

**Date:** 17 December 2026
**Company:** Naija Harvest Foods (fictional/synthetic)
**Currency:** Nominal NGN; 2026–2030, five year-end discount periods
**Decision status:** **Not investment-ready.** This is a conditional analytical demonstration, not an actual company valuation or a recommendation to invest.

## 1. Decision summary

The existing evidence from Phases D–H indicates substantial liquidity and debt-service risk. Eleven of 48 monthly financing/operating paths maintain the cash floor, but **no path** passes the illustrative 1.25× annual debt-service coverage screen in all five years. All three operating cases breach the cash floor without new funding in January 2026.

**Therefore:** a discounted-cash-flow sensitivity cannot establish financeable investment value. The DCF below tests how a hypothetical enterprise-value result changes with explicit assumptions **only**. No actual funding, capital structure, WACC, market multiple, company accounts or investment approval has been verified.

## 2. Method and source inputs

Source: `../05_Three_Statement_Model/Integrated_Projection_2026_2030_All_Scenarios.csv`, derived from the 2025 synthetic operating baseline and Phase C hypothetical forecast drivers. The present DCF is calculated separately from cash and debt-financing schedules to avoid treating financing proceeds as operating value.

Annual *unlevered free cash flow to the firm* (FCFF):

```
NOPAT_t = EBIT_t − max(0, EBIT_t) × illustrative cash tax rate
FCFF_t = NOPAT_t + depreciation_t − capex_t − Δ operating NWC_t
PV(FCFF_t) = FCFF_t / (1 + illustrative WACC)^t, t = 1,...,5
```

The cash tax convention is **25% on positive EBIT only**, with no carryforward, deferred tax or tax shield. It is a modelling choice, not a verified Nigerian statutory effective tax rate. Negative EBIT incurs no tax benefit in this model.

For a terminal case with **positive 2030 EBIT, positive 2030 FCFF and positive normalized terminal FCFF**, the following *illustrative* perpetuity is calculated:

```
Terminal EBIT_2031 = EBIT_2030 × (1 + g)
Terminal NOPAT = Terminal EBIT_2031 − max(0, Terminal EBIT_2031) × 25%
Terminal depreciation = 2030 depreciation × (1 + g)
Terminal capex = max(2030 capex, 2030 depreciation) × (1 + g)
Incremental terminal NWC = max(0, 2030 operating NWC × g)
Terminal FCFF = Terminal NOPAT + terminal depreciation − terminal capex − incremental terminal NWC
Terminal value at end-2030 = Terminal FCFF / (WACC − g)
Illustrative enterprise value = PV(2026–2030 FCFF) + PV(terminal value)
```

**Important:** the terminal capex normalization is a simplified replacement-capital rule, not sourced asset-life analysis. Requiring capex at least as large as annual depreciation helps avoid assuming a manufacturing business grows forever while failing to replace machinery. It is not a fully calibrated long-run reinvestment policy. Working capital scales with nominal long-run growth as a simplified ongoing investment requirement. Foreign exchange and local price growth are embedded only through the existing forecast, not added twice in the DCF.

## 3. Explicit discount and terminal assumptions

| Input | Sensitivities | Status |
|---|---|---|
| Nominal NGN discount rate, labelled 'WACC' for sensitivity | 25%, **30%**, 35% | Entirely illustrative; **not** a market-calibrated WACC |
| Nominal perpetuity growth | 2%, **4%**, 6% | Entirely illustrative, subject to g less than WACC |
| Unlevered tax | 25% of positive EBIT | Simplified hypothetical cash tax |
| Explicit forecast | 2026–2030, year-end cash flows | From validated but synthetic Phase D projection |
| Terminal capex | At least 2030 depreciation, escalated with growth | Simplified normalized reinvestment |
| Funding and legacy debt | **Excluded** from FCFF, analyzed separately | Liquidity screening in Phases E–G |
| Historical opening position and discount rate evidence | Not verified | No credible present-day equity valuation can be asserted |

A nominal naira discount rate must ultimately reflect appropriate country, currency, inflation, capital structure and business risks, sourced at a specified valuation date. These nine rate/growth combinations are **illustrative sensitivities only**, not a fair-value range.

## 4. Results and eligibility gates

- **Downside:** continuing negative 2030 EBIT/FCFF; **no terminal value** assigned.
- **Base:** continuing negative 2030 EBIT/FCFF; **no terminal value** assigned.
- **Upside:** positive 2030 EBIT and FCFF; a theoretical terminal value can be tested *only* as a going-concern teaching example. The underlying cash and debt-service issues **still fail an investment-readiness screen**.

At 30% nominal discount rate and 4% terminal growth for **upside only**:

| Component | Illustrative amount |
|---|---:|
| Present value of explicit five-year FCFF | **₦3.05m** |
| Normalized terminal-year FCFF | **₦35.93m** |
| Theoretical enterprise value under assumed perpetuity | **₦40.26m** |

**This ₦40.26m is not equity value or an investable transaction price.** It assumes perpetuity despite earlier unfunded deficits, lacks market-calibrated WACC, ignores financing dilution, lacks verified net debt and cash, and does not show an economically sustainable 13-week cash path or an executable investor return. It must **not** be compared directly with a hypothetical equity cheque as though proceeds and enterprise value were equivalent.

If the company cannot fund its early operating deficits, terminal-value arithmetic is not an economically executable business plan. For investment-committee purposes, **the decision is still 'defer'**.

## 5. Terminal fragility and economic interpretation

- The future-value contribution is highly sensitive to WACC minus g and the assumption that the company has recovered enough to sustain positive unlevered earnings.
- The upside is not evidence of value creation: its growth, margin and fixed-cost savings inputs are low-confidence hypotheses and its near-term operating and liquidity risks are acute.
- Persistent-loss scenarios should not be awarded a positive terminal value merely because a spreadsheet can compute one.
- The year-end model's depreciation, assets and maintenance capital requirements are synthetic. A more credible terminal forecast requires unit-economics and replacement-capex evidence.
- Realistically, the next financing and strategic decision is about **rescue economics and alternative restructuring**, not unconditional expansion.

## 6. Next decision gate

Before presenting an investment-ready equity value or return estimate, obtain: source-backed audited/reconciled statements, end-2025 cash and debt, full capital structure and ownership, actual working-capital data, verified cost-reduction plans, signed customer demand evidence, plant capacity and asset replacement plans, a dated term sheet and 13-week cash forecast, dated NGN discount-rate benchmarks, and documented exit/reinvestment strategy.

**Recommend:** maintain the committee's defer decision; use the conditional DCF only as a **clearly labelled technical appendix** in the portfolio. Do not claim any of the modeled financing terms is available or that an investor would earn the theoretical discount rate. A formal investment memo should show 'valuation not investment-grade' and distinguish enterprise value from equity value.

## 7. Files and reproducibility

- `Phase_I_Conditional_DCF.ps1`: formula-based DCF recalculation from Phase D and G inputs.
- `Phase_I_FCFF_Bridge_2026_2030.csv`: unlevered tax/NOPAT, depreciation, capex, NWC movement and FCFF, 15 case-year rows.
- `Phase_I_Conditional_DCF_Grid.csv`: 27 discount-rate/terminal-growth combinations including noneligibility and cash/debt-service flags.
- `Phase_I_Conditional_DCF_and_Limitations.md`: this note.

Run from Project 2 root:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\06_DCF_and_Valuation\Phase_I_Conditional_DCF.ps1
```

The script verifies 15 forecast entries, 48 investment-screen observations, creates nine sensitivity rows per operating case, excludes loss-making cases from terminal values and explicitly marks **all** combinations as not presently investable. Values are synthetic, calculation precision is greater than two decimal places and currencies are NGN.

**No publication or original SME data changes occurred.**
