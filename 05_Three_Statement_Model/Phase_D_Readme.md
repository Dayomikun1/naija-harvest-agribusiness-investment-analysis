# Phase D — Integrated three-statement projection engine

Date: 17 December 2026 | Fictional Naija Harvest Foods | Nominal NGN | Draft, low-confidence hypothetical assumptions.

## Status
**Workbook built and verified in desktop Excel.** [Open the editable model](Naija_Harvest_Phase_D.xlsx). [Review all 660 comparisons](Excel_Reconciliation.csv). All accounting differences were below NGN 0.01. Index tolerance was 1e-10. The three cases fail liquidity in 2026.

## Workbook guide

Dashboard shows NGN millions. Historical reproduces Phase B in NGN. Opening uses a hypothetical equity residual only at inception. Drivers converts register percentage points to Excel percentages, so type 10% for ten percent. Edit blue cells on a copy. Shared rows affect every case. Keep zero exclusions unchanged. Principal due in 2026 determines the opening debt split. All remaining debt is due by 2030. A draw without repayment will trigger the maturity check.

Downside, Base and Upside each show income (rows 4–20), operating working capital (21–26), cash flows (28–40), balance sheet (41–52), liquidity (53–57) and checks (58–70). The chart tracks year-end gaps, which must not be summed across years. The dashboard Checks column tests accounting and schedule status only. Review debt service and liquidity separately. Negative cash and resulting negative assets illustrate an infeasible continuation. The annual model cannot establish intrayear liquidity.

## Reproduction

Run from Project 2 root with existing Node.js, Windows PowerShell and desktop Excel. Model_Layout.js defines formulas and sheet structure. Build_Excel.ps1 uses a separate Excel instance and recalculates with iteration disabled. The reference CSV is used only for comparison. The following command reopens the saved workbook read-only, rebuilds calculation dependencies, compares outputs, runs temporary shocks and refreshes the reconciliation CSV.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\05_Three_Statement_Model\Build_Excel.ps1 -VerifyOnly
```

Omitting -VerifyOnly rebuilds and replaces the workbook from the original inputs. Preserve edited copies separately. Regression tests assume the supplied Phase C baseline. The comparison file describes that baseline and does not update interactively.

## Files
- `Build_Projection_Engine.ps1`: Recomputes scenario-year forecast based on Phase C register, 2025 historical anchor and hypothetical opening balance sheet.
- `Integrated_Projection_2026_2030_All_Scenarios.csv`: 15 scenario-years (Downside, Base, Upside x 2026–2030), with operating P&L, working capital, cash flows, balances, liquidity gaps and six reconciliation controls.

## Formula contract
Each case compounds a 2025 volume index and price index, separately from local+FX weighted unit-cost inflation. Historical synthetic net revenue and estimated COGS are multiplied by these indices. Fixed expense growth is compound and variable expense is a revenue share. Model assumes hypothetical opening PPE depreciates over five years and maintenance capex vintages begin depreciation one year after spend. Interest uses beginning debt, paid same year; principal occurs year-end. Cash tax applies only to positive annual pretax profit. Operating NWC is receivables plus inventory minus payables using stated DSO/DIO/DPO. No cash, debt or equity plugs.

At each year-end: CFO = net income + depreciation − change in NWC; CFI = −capex; CFF = new debt − principal + equity contributions − distributions. Balance sheet equity rolls by net income plus contributions less distributions; cash/debt/PPE roll forward independently. No historical unsupported balances are inserted into Project 1.

## Validation
Run:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\05_Three_Statement_Model\Build_Projection_Engine.ps1
```
Tests: for every year in every case, balance sheet, cash bridge, PPE rollforward, debt rollforward, equity rollforward and independent CFO calculation each reconcile within ₦0.01. 3 cases x 5 years x 6 checks = 90 checks, passed.

**Caution:** Mathematical balance does not imply fundability. All 2026 cases breach the assumed ₦4m minimum liquidity floor, even though no debt/equity rescue funding is assumed. Negative closing cash represents an **unfunded, infeasible cash deficit**, not permission to operate with negative physical cash.

## Headline projections — illustrative, not approved
| Case | 2026 net income | 2026 closing cash | Minimum 2026 liquidity gap | 2030 net income | 2030 closing cash |
|---|---:|---:|---:|---:|---:|
| Downside | -₦70.96m | -₦75.67m | ₦79.67m | -₦151.69m | -₦569.15m |
| Base | -₦46.18m | -₦42.50m | ₦46.50m | -₦30.18m | -₦172.61m |
| Upside | -₦32.09m | -₦26.84m | ₦30.84m | +₦34.78m | +₦39.93m |

An upside 2030 positive cash balance does not eliminate the earlier unresolved cash deficits; in the absence of financing, the entire upside path is not operationally feasible.

## Model judgement
The new scenarios include explicit input-cost inflation and depreciation, unlike the simpler Project 1 operating turnaround model. Therefore the financial results may differ sharply from Project 1's Phase F model; this is **not a reconciled forecast update** or evidence of a real deterioration. The different assumptions and model definitions must be explained in any investment memo.

Do not use these figures as a valuation or investment recommendation. No real borrower or investor commitments, audited historical statements, tax schedules, capital expenditure quotes, WACC or discounted cash flow have been established.

## Outstanding evidence
Assumptions remain hypothetical. Demand, capacity, actual cash timing, debt terms and financing availability require review before any feasibility decision. No DCF or publication is included.
