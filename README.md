# Naija Harvest Foods — Agribusiness Investment & Turnaround Assessment

**Portfolio Project 2 | Investment analysis, financial modelling, cash-flow feasibility, sensitivity and decision support**

> **Important:** Naija Harvest Foods is a fictional Nigerian food-processing business. All historical records and forecasts are synthetic. The project illustrates an analytical workflow and is not a real-world valuation, investment opportunity or audited financial statement.

## Business question

Building on [Project 1 — SME Business Performance Analysis](https://github.com/Dayomikun1/naija-harvest-sme-business-analysis), this project asks:

**Can the hypothetical SME fund a turnaround, sustain operations and justify expansion investment under realistic downside risks?**

The core finding is that the hypothetical company exhibits growing operating losses, significant near-term funding needs and weak debt-service coverage even in scenarios with eventual profitability. **The investment committee recommendation is to defer unconditional investment and expansion.**

## Key historical evidence

| NGN millions | 2024 | 2025 |
|---|---:|---:|
| Net revenue | 123.46 | 110.92 |
| Estimated gross profit | 43.63 | 39.52 |
| Operating expenses | 72.38 | 82.44 |
| Estimated operating result | -28.75 | -42.92 |

These figures reconcile with the Project 1 synthetic sales and expenses source. The historical figures **do not** constitute a complete audited income statement or historical balance sheet.

## Analytical approach and outputs

1. **Source assessment** (`01_Project_Charter/`, `02_Source_Data/`): evidence register, charter, missing-history analysis and audit logs.
2. **Operating history** (`03_Historical_Financials/`): reconstruct 2024–2025 revenue, estimated COGS, expenses and operating losses from synthetic transactions.
3. **Assumptions** (`04_Assumptions/`): low-confidence hypotheses for the opening balance sheet, revenue, inflation, FX, capex, tax, debt, liquidity and scenarios.
4. **Integrated model** (`05_Three_Statement_Model/`): Excel workbook and script-driven 2026–2030 income statement, cash flow and balance sheet with Downside, Base and Upside.
5. **Funding feasibility** (`06_DCF_and_Valuation/`): year-end equity buffers, monthly funding structures, repayment and debt-service calculations.
6. **Sensitivity and decision screening** (`07_Sensitivity_Analysis/`): 48 financing/operating paths, 30 sensitivity comparisons and feasibility gates.
7. **Investment committee memo** (`08_Investment_Memo/`): decision and documented diligence conditions.
8. **Presentation** (`09_Presentation/`): twelve-slide portfolio briefing; available from the ChatGPT conversation artifact, to be saved locally before publication.

## Headline findings

- Monthly cash-floor passes: **11 of 48** tested paths; **37 fail**.
- Under the illustrative 1.25× annual service-coverage screen, **none of 48** passes every year. This is not a contractual bank covenant.
- Indicative 2026 funding gap to the assumed cash floor: Downside **₦79.67m**, Base **₦46.50m**, Upside **₦30.84m**.
- Maximum modeled funding gaps through 2030: Downside **₦573.15m**, Base **₦176.61m**, Upside **₦37.86m**.
- ₦40m hypothetical equity in January 2026 meets the monthly cash floor for the upside case only, but does not cure all annual debt-service tests.
- Conditional discounted cash flow (validated in `06_DCF_and_Valuation/Naija_Harvest_Phase_I_Conditional_DCF_Verified.xlsx`; the original workbook is retained for audit): only the upside case has positive terminal economics within the model. At an **illustrative** 30% nominal NGN discount rate and 4% terminal growth, calculated **enterprise value ≈ ₦40.26m**. This is **not** verified equity value, a market valuation or an investable outcome.

## Technical controls

- The historical reconstruction checked **2,500 sales lines** and **240 expense records**, annual SQL tie-outs and 24 monthly totals.
- Phase D Excel matched the standalone projection engine in **660 comparisons**; its cash/debt/equity/PPE and balance controls passed.
- The Phase F monthly Excel workbook passed **112,320 monthly cell comparisons**, **2,640 service cell comparisons** and **672 decision comparisons** in the latest audit.
- The Phase G screen validated **48 paths**, **240 service observations** and **30 sensitivity deltas**.
- Phase I conditional DCF generated **15 FCFF bridges** and **27 WACC/terminal growth combinations**, withholding terminal values in loss-making cases.

Passing model reconciliation checks does **not** verify assumptions or establish economic investability.

## Important limitations

Historical cash, debt, working capital, assets, depreciation and tax are not supported by real accounts. Pro forma opening balances, scenarios, equity/loan terms, payment calendars, nominal discount rates and terminal growth are all hypothetical. Monthly timing does not capture day-to-day payment failures. A negative cash balance is an unfunded deficit, not a bank facility. Funding a cash shortfall alone does not produce positive project NPV. The project does not estimate a real company's value or predict actual investor returns.

## Reproduction

Open this folder in VS Code. Read `AGENTS.md` and the phase completion logs. Windows PowerShell is used for reconciliation and modelling, with Node.js for the monthly model generator. Important scripts:

- `03_Historical_Financials/Build_Historical_Operating_Statement.ps1`
- `04_Assumptions/Test_Phase_C.ps1`
- `05_Three_Statement_Model/Build_Projection_Engine.ps1`
- `05_Three_Statement_Model/Build_Excel.ps1 -VerifyOnly`
- `06_DCF_and_Valuation/Phase_E_Liquidity_Financing.ps1`
- `06_DCF_and_Valuation/Phase_F/Build_Monthly.ps1 -VerifyOnly`
- `07_Sensitivity_Analysis/Phase_G_Investment_Screening.ps1`
- `06_DCF_and_Valuation/Phase_I_Conditional_DCF.ps1`

Run scripts on a **copy** when testing changes. The phase scripts may regenerate CSV exports; Excel `-VerifyOnly` checks reopen the current workbook. Source references are described in `02_Source_Data/Source_Inventory_and_Provenance.md`.

## Ethics and publication

This README is a **local publication draft**, not a public repository. Review formula outputs, names and narrative before pushing. Keep original Project 1 files intact, omit any personal credentials, and publish only suitable synthetic/derived artifacts and clearly labelled limitations.

**Overall portfolio decision:** **DEFER** unconditional financing or expansion, subject to stronger evidence on sales recovery, unit economics, opening cash and debt, timely capital, liquidity and investor returns.

## Python workflow and validation

The repository includes **12 Python files in total** covering the historical reconstruction, assumption tests, three-statement model, cash needs, monthly Excel checks, sensitivity screen, DCF and release packaging, including the two shared helper modules (`portfolio_io.py` and `portfolio_excel.py`). The original PowerShell and Node.js scripts are retained for independent reconciliation.

Install the Windows Excel automation dependency with `py -m pip install -r requirements.txt`. **Requirements:** Python 3.15 (tested on Windows with `py`), `pywin32` and Microsoft Excel for the two Excel model builders; Node.js for the existing formula layout generators. The stand-alone financial calculation scripts use the Python standard library.

Examples from the Project 2 root:

```powershell
py .\04_Assumptions\Test_Phase_C.py
py .\05_Three_Statement_Model\Build_Excel.py -VerifyOnly
py .\06_DCF_and_Valuation\Phase_F\Build_Monthly.py -VerifyOnly
py .\06_DCF_and_Valuation\Audit_Verified_Workbook.py
```

**Read [PYTHON_QA_REPORT.md](PYTHON_QA_REPORT.md)** for all 12 scripts, validation coverage, 7,472 cross-language CSV field comparisons and limits. The historical rebuild script needs the sibling *Project 1* synthetic Sales/Expenses and SQL control files. For scripts without `-VerifyOnly`, run on a copy to avoid regenerating existing Excel/CSV outputs. The release contains only the **corrected verified** Phase I Excel DCF workbook; the original incorrect file is intentionally excluded.
