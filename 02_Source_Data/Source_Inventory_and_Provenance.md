# Source inventory | Naija Harvest Foods

All paths below are relative to `../01_SME_Business_Performance/` from Project 2 root. Read-only review on 17 December 2026. All company data are synthetic. The live master was used, excluding backup versions.

| Source | Evidence and permitted use | Limitation |
|---|---|---|
| SME_Data_Dictionary.xlsx → Data Dictionary | DiscountAmount_NGN applies once per sales line. UnitCostAtSale_NGN is illustrative per pack. Amount_NGN is expense value. ClosingStock is finished packs. | No stock valuation or settlement evidence |
| 06_SQL_Queries/01_Data_Import/Sales.csv | InvoiceDate, SalesLineID, QuantitySold, UnitSellingPrice_NGN, DiscountAmount_NGN, UnitCostAtSale_NGN. Primary arithmetic source for revenue and estimated cost. | Invoice dates do not establish collections |
| 06_SQL_Queries/01_Data_Import/Expenses.csv | Month, ExpenseID, ExpenseCategory, Amount_NGN and CostType. Aggregate separately to avoid multiplying expenses across sales lines. | Classification requires review for future behaviour and cash timing |
| 06_SQL_Queries/11_Financial_Analysis.sql and 06_SQL_Queries/Query_Results/11_Financial_Analysis_1.csv | Annual sales view and expense aggregates joined by year. Control fields Revenue, GP, Expenses and EstimatedOperatingProfit. | Saved results from the same underlying data |
| 05_Excel_Analysis/SME_Analysis_Master.xlsx → Annual Performance | B/C for 2024/25, rows 2–4 and 6–7. Cross-check revenue, COGS, GP, expense and operating result. | Stored workbook values rounded to kobo |
| 08_Root_Cause_Analysis/Evidence/Monthly_Profit.csv | M and OP for monthly coverage, loss frequency and annual tie-out | Operating timing only |
| 09_Recommendations_and_Report/Phase_F_Turnaround_Model.xlsx → Baseline B2:B6, B9 and 09_Recommendations_and_Report/Phase_F_Model_Guide.md | 2025 anchor, fixed and variable split, 2026–28 scenario mechanics and break-even logic | “Actual” means synthetic baseline. Proposed inputs are unvalidated |
| 09_Recommendations_and_Report/Phase_G_Final_Business_Report.docx | Executive decision, methodology and historical performance. Compare rounded figures and investigate the stabilisation-first thesis. | Narrative in NGN millions, unsuitable for exact inputs |

## Transfer policy

Use the transaction recomputation and [audit controls](../01_Project_Charter/Phase_A_Audit_Log.md) together. These sources share a common origin. Agreement checks processing consistency only. Preserve source versions and investigate any future differences before refreshing the model.

Reuse Phase F’s separation of fixed expense growth, variable expense as a revenue share and incremental implementation expense. Break-even revenue equals fixed plus implementation expense divided by gross margin less variable expense ratio, only for a positive spread. Reassess capacity steps and avoid counting savings twice. Implementation expense supplies no capex evidence. Rebuild the five-year drivers, opening balances, working capital, asset, tax, financing and cash schedules and valuation separately. Operating break-even alone cannot establish solvency.
