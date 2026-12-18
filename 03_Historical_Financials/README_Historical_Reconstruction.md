# Phase B — Historical operating reconstruction (2024–2025)

**Status:** Recomputed and reconciled on 17 December 2026. Values are synthetic; NGN, nominal.

## Outputs
- `Historical_Operating_Statement_2024_2025.csv`: annual reconstructed operating statement and marked unknown lower-statement lines.
- `Monthly_Operating_Reconstruction_2024_2025.csv`: 24 months of transaction-derived amounts.
- `Build_Historical_Operating_Statement.ps1`: reproducible PowerShell calculation and reconciliation checks.

## Reconstructed historical figures

| Metric | 2024 | 2025 |
|---|---:|---:|
| Net sales | ₦123,456,539.69 | ₦110,917,757.01 |
| Estimated COGS | ₦79,830,992.87 | ₦71,397,014.77 |
| Estimated gross profit | ₦43,625,546.82 | ₦39,520,742.24 |
| Fixed operating expenses | ₦47,336,382.01 | ₦54,061,648.15 |
| Variable operating expenses | ₦25,043,365.78 | ₦28,377,472.74 |
| Total operating expenses | ₦72,379,747.79 | ₦82,439,120.89 |
| Estimated operating profit/(loss) | **−₦28,754,200.97** | **−₦42,918,378.65** |

## Calculation basis
Revenue is line quantity times unit price minus line discount. COGS is line quantity times illustrative unit cost. Gross profit equals net revenue less COGS. Operating expenses aggregate **separately** from the sales table, by `CostType`; operating result equals GP less operating expenses. The `CostType` coding is synthetic and does not validate future cost behavior.

## QA results
- PASS: 2,500 sales rows, 2,500 distinct sales IDs, 240 expense rows and 240 distinct expense IDs.
- PASS: 2024 and 2025 revenue, GP, expenses and operating result reconcile to the saved SQL annual control at ≤₦0.01.
- PASS: 12 months per year and each monthly component sums exactly to the associated annual amount.
- The script ran using Windows PowerShell with process-specific execution-policy bypass. It does not change system execution policy.

## Repeat
From a PowerShell terminal:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\03_Historical_Financials\Build_Historical_Operating_Statement.ps1
```
Run from Project 2 root. The script reads the **sibling Project 1** data files and writes the two Project 2 CSV outputs. No source file is edited.

## Important limits
These are **not** audited accounts. COGS and gross profit rely on illustrative sales unit costs. Expense category classifications are not independently audited. The following remain **unknown**, not zero: depreciation and amortization, financing cost, taxes, net income, opening/closing cash, assets, liabilities, equity, working capital, capital expenditure and cash flows. Therefore the operating result should not be labelled EBIT, EBITDA, net income or cash burn. A historical balance sheet and cash-flow statement cannot be constructed from the available source data.

## Gate for next phase
Proceed to Phase C **assumption governance and pro forma opening balance design**, with all hypothetical entries clearly labelled. Do not produce a definitive DCF or investment recommendation without examining liquidity, growth reinvestment and discount-rate assumptions.
