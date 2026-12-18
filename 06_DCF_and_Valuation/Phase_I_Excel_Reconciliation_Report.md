# Phase I | Excel reconciliation

18 December 2026 · Naija Harvest Foods · Synthetic case · Nominal NGN

**Passed after correction.** Use [the verified workbook](Naija_Harvest_Phase_I_Conditional_DCF_Verified.xlsx). The [original workbook](Naija_Harvest_Phase_I_Conditional_DCF.xlsx) remains unchanged for comparison. It contains 18 incorrect terminal FCFF amounts, though the exclusion of those cases prevented any change to enterprise value.

## Findings and corrections

- In DCF Sensitivity I4:I21, multiplying negative terminal EBIT by 75% implied tax relief on losses. The largest overstatement was NGN 40,038,577.90 in downside at 6% growth. The correction in I4:I30 subtracts 25% tax only on positive terminal EBIT, consistent with the annual bridge and PowerShell. The nine upside rows retain their original economics.
- J4:J30 now flags INVALID WACC/G when WACC is at or below growth. K and L then remain blank. Previously an eligible row could divide by zero or produce a misleading negative perpetuity.
- No broken references, circular references, external workbook links or Excel error values found. No changes to historical data, PowerShell or CSVs.

## How the checks were performed

Ran [the original PowerShell valuation logic](Phase_I_Conditional_DCF.ps1) through its assertions in memory before the CSV export statements. It read the 15 Phase D projections and 48 Phase G screening paths. Compared the regenerated fields with both existing CSVs. No differences outside tolerance.

Desktop Excel rebuilt calculation dependencies with iteration disabled on the original, after the changes, after reopening the saved copy and after restoring the stressed inputs. The four sheets contain 357 formulas (60 bridge, 297 sensitivity). Compared all bridge columns, sensitivity inputs, explicit present values, 2030 anchors, terminal reinvestment, terminal FCFF, eligibility, discounted terminal value and conditional enterprise value. Monetary tolerance was NGN 0.01. Blanks are distinct from zero. The 18 base and downside rows exclude terminal and enterprise value. All nine upside rows qualify for the conditional calculation. No case is marked investment-ready.

## Central upside result

DCF Sensitivity row 26 at 30% WACC and 4% growth gives **NGN 40,264,626.68**. Present value of five annual FCFFs is NGN 3,048,865.88. Normalized 2031 FCFF of NGN 35,926,673.84 divided by the 26-point spread and discounted five years gives NGN 37,215,760.81. The sum uses unrounded amounts. Terminal value provides about 92.4% of the total.

## Live input tests

Changed Assumptions B6 and B9, rebuilt Excel and checked L26 against the corresponding PowerShell cases. Restored 30% and 4% and repeated the full comparison.

| WACC | Growth | Excel EV in NGN | Result |
|---:|---:|---:|---|
| 25% | 4% | 62,807,256.26 | Higher EV |
| 35% | 4% | 25,983,487.64 | Lower EV |
| 30% | 2% | 37,172,306.37 | Lower EV |
| 30% | 6% | 43,872,333.71 | Higher EV |
| 30% | 30% or 31% | Blank | Both invalid spreads blocked |
| 30% | 4% | 40,264,626.68 | Restored |

All requested checks completed. This verifies spreadsheet arithmetic only. Rates are hypothetical and funding and debt-service constraints remain unresolved. The result is conditional enterprise value, with no conclusion on market value or equity value.

## Annual FCFF reconciliation

[Bridge CSV](Phase_I_FCFF_Bridge_2026_2030.csv) · Reconciled values in NGN

| Excel row | Case | Year | FCFF | Result |
|---:|---|---:|---:|---|
| 4 | Downside | 2026 | -75,666,621.23 | Pass |
| 5 | Downside | 2027 | -88,995,746.75 | Pass |
| 6 | Downside | 2028 | -110,538,759.01 | Pass |
| 7 | Downside | 2029 | -128,887,149.83 | Pass |
| 8 | Downside | 2030 | -151,063,333.86 | Pass |
| 9 | Base | 2026 | -43,301,078.79 | Pass |
| 10 | Base | 2027 | -35,277,041.15 | Pass |
| 11 | Base | 2028 | -28,358,597.11 | Pass |
| 12 | Base | 2029 | -26,825,609.60 | Pass |
| 13 | Base | 2030 | -27,244,957.82 | Pass |
| 14 | Upside | 2026 | -28,242,153.08 | Pass |
| 15 | Upside | 2027 | -3,741,007.03 | Pass |
| 16 | Upside | 2028 | 15,239,103.29 | Pass |
| 17 | Upside | 2029 | 28,165,732.92 | Pass |
| 18 | Upside | 2030 | 37,832,094.10 | Pass |

## Sensitivity reconciliation

[Grid CSV](Phase_I_Conditional_DCF_Grid.csv) · Reconciled values in NGN after correction

| Excel row | Case | WACC | Growth | Terminal FCFF | EV | Result |
|---:|---|---:|---:|---:|---:|---|
| 4 | Downside | 25% | 2% | -154,977,307.32 | Excluded | Pass |
| 5 | Downside | 25% | 4% | -158,865,641.43 | Excluded | Pass |
| 6 | Downside | 25% | 6% | -162,753,975.55 | Excluded | Pass |
| 7 | Downside | 30% | 2% | -154,977,307.32 | Excluded | Pass |
| 8 | Downside | 30% | 4% | -158,865,641.43 | Excluded | Pass |
| 9 | Downside | 30% | 6% | -162,753,975.55 | Excluded | Pass |
| 10 | Downside | 35% | 2% | -154,977,307.32 | Excluded | Pass |
| 11 | Downside | 35% | 4% | -158,865,641.43 | Excluded | Pass |
| 12 | Downside | 35% | 6% | -162,753,975.55 | Excluded | Pass |
| 13 | Base | 25% | 2% | -30,724,849.53 | Excluded | Pass |
| 14 | Base | 25% | 4% | -31,709,915.02 | Excluded | Pass |
| 15 | Base | 25% | 6% | -32,694,980.52 | Excluded | Pass |
| 16 | Base | 30% | 2% | -30,724,849.53 | Excluded | Pass |
| 17 | Base | 30% | 4% | -31,709,915.02 | Excluded | Pass |
| 18 | Base | 30% | 6% | -32,694,980.52 | Excluded | Pass |
| 19 | Base | 35% | 2% | -30,724,849.53 | Excluded | Pass |
| 20 | Base | 35% | 4% | -31,709,915.02 | Excluded | Pass |
| 21 | Base | 35% | 6% | -32,694,980.52 | Excluded | Pass |
| 22 | Upside | 25% | 2% | 35,475,424.85 | 57,289,642.27 | Pass |
| 23 | Upside | 25% | 4% | 35,926,673.84 | 62,807,256.26 | Pass |
| 24 | Upside | 25% | 6% | 36,377,922.82 | 69,486,473.20 | Pass |
| 25 | Upside | 30% | 2% | 35,475,424.85 | 37,172,306.37 | Pass |
| 26 | Upside | 30% | 4% | 35,926,673.84 | 40,264,626.68 | Pass |
| 27 | Upside | 30% | 6% | 36,377,922.82 | 43,872,333.71 | Pass |
| 28 | Upside | 35% | 2% | 35,475,424.85 | 24,112,134.77 | Pass |
| 29 | Upside | 35% | 4% | 35,926,673.84 | 25,983,487.64 | Pass |
| 30 | Upside | 35% | 6% | 36,377,922.82 | 28,112,958.14 | Pass |
