# Phase G — Investment screening and sensitivity review

**Date:** 17 December 2026 | **Company:** Naija Harvest Foods, fictional/synthetic | **Decision status:** Conditional, not approved.

## Scope and evidence
This stage **does not recalculate an enterprise valuation**. It checks the 48 monthly Phase F funding-and-improvement test paths and five years of service coverage per path against cash-floor and debt-service thresholds. Phase G also compares the peak remaining liquidity gap for ten alternative structures/operating sensitivities relative to ₦40m upfront equity in each of Downside, Base and Upside.

Inputs: `../06_DCF_and_Valuation/Phase_F/Funding.csv`, `Debt_Service.csv`, Phase D annual projection output.

## Reproducible screening
Run:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\07_Sensitivity_Analysis\Phase_G_Investment_Screening.ps1
```

Generated files:
- `Phase_G_Screening_48_Paths.csv`: 48 complete decision-screen rows.
- `Phase_G_Sensitivity_vs_40m_Equity.csv`: 30 scenario-specific comparison deltas.
- `Phase_G_Gates_By_Scenario.csv`: counts of liquidity and service passes/failures.

The script validates 48 unique case/test pairs, 240 annual debt-service observations, the worst service ratio per path, liquidity flags, and total pass/fail counts. It does not modify the earlier models.

## Results

| Operating case | Tested financing paths | Monthly cash floor passes | Monthly cash floor fails | Annual 1.25× coverage passes in all years |
|---|---:|---:|---:|---:|
| Downside | 16 | 2 | 14 | 0 |
| Base | 16 | 2 | 14 | 0 |
| Upside | 16 | 7 | 9 | 0 |
| **Total** | **48** | **11** | **37** | **0** |

**Interpretation matters:** the annual 1.25× coverage test is a *hypothetical diagnostic* for all paths, not a genuine lender covenant on equity-only paths. Thus an equity path can pass cash liquidity yet still show inadequate cash generation to cover existing scheduled debt service from operations. Equity can subsidise debt service for a period, but doing so does not establish long-run investability.

### Decision significance
- **Unfunded continuation fails** across all operating cases and first hits the cash floor in January 2026.
- **₦40m equity in January 2026** preserves the monthly floor only for the upside assumptions, but its minimum excess cash at the trough is thin. The base and downside still need substantial resources.
- **₦40m amortising loan** fails monthly floor even for upside and fails the hypothetical coverage gate; the loan incurs additional fees, coupons and repayments.
- **Funding timing is decisive**. A delayed April equity infusion fails the early months even if it later clears accumulated payment arrears.
- **Operational improvement sensitivities matter**, but unverified cost savings or margin lift cannot be treated as commitments. The case needs to be investable under downside stress, not just at a single optimistic path.

## Explicit provisional decision
**Do not approve unconditional turnaround or expansion investment from this model.** Consider a conditional, staged *equity-like rescue framework* only if a revised, evidence-supported operating plan delivers (a) committed and timely capital, (b) 13-week cash resilience, (c) documented customer/operational economics, (d) a sustainable debt-service path and (e) governance for stopping or revising the turnaround. Large continuing deficits, especially downside, justify testing restructuring and non-investment alternatives rather than simply enlarging the capital injection.

### What a DCF would require
An illustrative DCF can be constructed as a **conditional academic sensitivity** only after defining normalized unlevered FCFF, asset replacement/reinvestment, taxes, WACC appropriate to nominal NGN, long-run growth, credible terminal economics and the cost/timing of injecting capital. Distinguish enterprise value from equity value and show downside/terminal fragility. **Do not use an unconstrained perpetuity terminal value for a scenario with persistent losses, unfinanceable cash or uneconomic reinvestment.** Discounting unfinanceable future cash flows does not make them feasible.

## Limitations
All opening balance-sheet amounts, operating cases, minimum floor, 40m and 50m financing offers, 18% loan APR, thresholds and payment timing are hypothetical. Underlying source data are synthetic. Monthly models omit intra-month liquidity, supply disruptions, contractual remedies, real default timing, dilution, lender restrictions and investor returns. Mechanical model consistency is not independent verification of the business case. The test paths are an intentionally selected grid, not a statistically representative sample and cannot support a probability-of-success estimate.

## Next deliverable
A preliminary investment-committee memo should communicate why the company is not presently investment-ready, scenario-specific gating items and what evidence could change the decision. If building a DCF for portfolio purposes, label it conditional and do not confuse theoretical valuation with a funding approval.
