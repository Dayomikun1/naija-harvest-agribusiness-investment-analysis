# Codex Instructions — Project 2: Agribusiness Financial Model & Investment Assessment

## Purpose
Develop an investment-readiness and valuation case study for the same fictional Nigerian food-processing SME studied in Project 1 (Naija Harvest Foods). Reuse audited/reconciled Project 1 analysis as the **historical starting point** while keeping this a distinct portfolio deliverable focused on modelling, business valuation and investment judgement.

## Workspace
Project 2 root: `02_Agribusiness_Investment_Analysis/`
Project 1 source: sibling `01_SME_Business_Performance/`
Project 1 curated copy: sibling `naija-harvest-sme-business-analysis/` (if needed).
Sections:
- `01_Project_Charter/`
- `02_Source_Data/`
- `03_Historical_Financials/`
- `04_Assumptions/`
- `05_Three_Statement_Model/`
- `06_DCF_and_Valuation/`
- `07_Sensitivity_Analysis/`
- `08_Investment_Memo/`
- `09_Presentation/`

## Critical source and integrity rules
1. The company and all underlying records are **synthetic**. Never present them as audited real-company statements, actual investment opportunities or verified forecasts.
2. Do not assume that Project 1 has complete historical financial statements. Its expense, gross profit and revenue estimates support an **income statement reconstruction only**, not a historical cash-flow statement or balance sheet. Cash, debt, receivables, capex, tax, assets and working capital are not evidenced. Show clearly which line items are assumptions.
3. Project 1's existing `Phase_F_Turnaround_Model.xlsx` is an **operating scenario model**, not a complete three-statement model or defensible standalone DCF. Reference it, do not mislabel it.
4. Validate all source figures and document reconciliation checks before extending the model. Main 2025 baseline: net revenue NGN 110,917,757.01; gross profit NGN 39,520,742.24; operating expenses NGN 82,439,120.89; estimated operating loss NGN 42,918,378.65. 2024 revenue NGN 123,456,539.69; GP NGN 43,625,546.82; expenses NGN 72,379,747.79; operating loss NGN 28,754,200.97. These are synthetic derived values; independently verify from Project 1 files.
5. If a three-statement model is constructed, clearly distinguish reconstructed/pro-forma assumptions from observable source inputs, and ensure balance sheet balances, cash-flow reconciles and zero hidden circular references.
6. For DCF, make explicit assumptions for discount rate/WACC, terminal growth, capex, tax, NWC and financing; document local currency, inflation and naira/FX scenarios. Never claim a market-calibrated WACC without sourced data or justified assumptions.
7. Include downside/base/upside sensitivities and explicit limitations; no unconditional investment recommendation from invented numbers.
8. Build readable, formula-driven, reusable Excel financial models with input formatting, checks, scenarios, charts and documentation; do not hardcode outputs.
9. Preserve Project 1 source files. Avoid unrequested deletion and destructive edits. Maintain a separate curated GitHub publication copy, and do not push/publish without explicit instruction.
10. Use `py` rather than `python` when running Python on the Windows laptop. Include tests and report changes/results at each phase.

## Delivery standards
Work phase by phase: charter and evidence map → historical financial reconstruction → explicit assumptions and 5-year projections → linked three-statement structure → DCF → sensitivities → investment memo → presentation and GitHub documentation. Document what is hypothetical versus actually grounded.
