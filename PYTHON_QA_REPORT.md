# Python code audit and GitHub inclusion

**Reviewed:** 18 December 2026
**Scope:** The 12 Python scripts in Portfolio Project 2 (Naija Harvest Foods) and the publication build copy. This is a fictional, synthetic financial model; technical tests do not validate business assumptions.

## Audit strategy
All 12 Python files passed Python 3.15.2 AST syntax parsing on the Windows PC. Calculations were tested in a separate **temporary workspace**, created by copying Project 2 files and only the synthetic Project 1 SQL import/control CSVs needed by the historical reconstruction. This protects the original datasets, workbooks, and financial exports. Numerical generated CSV fields were compared against existing previously validated project files at a tolerance of **₦0.01**; categorical fields required exact equality.

## Script inventory and result

| Python file | Purpose | Verified check |
|---|---|---|
| `portfolio_io.py` | CSV IO, constants, precision, tolerance, file schemas | Syntax + successfully imported and exercised in all calculation scripts |
| `portfolio_excel.py` | Excel automation, formula validation, workbook styling | Syntax + exercised in both workbook builds and read-only verifications |
| `Build_Publication_Candidate.py` | Copy an approved file list into separate release directory and compute SHA-256 manifest | Checked separately in isolated copy; does not push/upload GitHub |
| `03_Historical_Financials/Build_Historical_Operating_Statement.py` | Rebuild 2024–2025 synthetic history from Project 1 source | PASS, 2 annual and 24 monthly records reconciled |
| `04_Assumptions/Test_Phase_C.py` | Input hashes, historical checks, drivers, opening balance | PASS, including source hashes, 14 totals and opening balance |
| `05_Three_Statement_Model/Build_Projection_Engine.py` | Three-statement forecast, 2026–2030 | PASS, 15 forecast years/cases and 90 accounting checks |
| `05_Three_Statement_Model/Build_Excel.py` | Build and independently verify Phase D Excel | PASS in both build and `-VerifyOnly` modes; 660 comparisons and five stress tests |
| `06_DCF_and_Valuation/Phase_E_Liquidity_Financing.py` | Year-end funding needs | PASS, 15 annual rows and 3 scenario structures |
| `06_DCF_and_Valuation/Phase_F/Build_Monthly.py` | Build and verify monthly liquidity Excel | PASS in build and `-VerifyOnly` modes: 672 decision, 2,640 debt-service and 112,320 monthly cell comparisons |
| `06_DCF_and_Valuation/Phase_I_Conditional_DCF.py` | FCFF and theoretical valuation sensitivities | PASS, 15 FCFF bridges, 27 DCF results and upside EV ≈ ₦40.26m |
| `06_DCF_and_Valuation/Audit_Verified_Workbook.py` | Validate corrected Phase I Excel | PASS in native Excel: 15 FCFF, 27 sensitivity rows, 9 eligible EVs and 18 excluded blank EVs |
| `07_Sensitivity_Analysis/Phase_G_Investment_Screening.py` | Monthly funding and investment gate analysis | PASS, 48 screened paths, 30 sensitivity comparisons, 3 scenario summaries |

**Cross-language check:** 12 financial output CSVs generated in the isolated Python workflow matched **7,472 source field comparisons** at ≤₦0.01 for numeric values and exactly for labels/statuses.

The corrected DCF Excel workbook is `06_DCF_and_Valuation/Naija_Harvest_Phase_I_Conditional_DCF_Verified.xlsx`. The earlier original workbook contains 18 incorrect terminal loss-tax calculations and **must not** be used as the release candidate. The Python DCF calculation is consistent with the corrected workbook and independent PowerShell CSV output.

## Requirements and usage

- Windows with **Microsoft Excel** for native workbook automation.
- **Python 3.15.2** used during audit. Standard-library-only calculation scripts require no extra package.
- **pywin32** (import `win32com.client`) is required by `portfolio_excel.py` and Excel builders.
- **Node.js** is required for the project-provided `Model_Layout.js` and `Phase_F/Monthly.js` used to generate workbook formulas. Node scripts are included in this publication package.
- Historical rebuild depends on synthetic source files in the **sibling** `01_SME_Business_Performance/06_SQL_Queries` project. This release does not include that full Project 1 dataset; view the linked Project 1 repository or use the already exported historical CSVs.
- Run commands from the Project 2 root with `py`, for example:

```powershell
py .\04_Assumptions\Test_Phase_C.py
py .\05_Three_Statement_Model\Build_Excel.py -VerifyOnly
py .\06_DCF_and_Valuation\Phase_F\Build_Monthly.py -VerifyOnly
py .\06_DCF_and_Valuation\Audit_Verified_Workbook.py
```

**Safety:** `Build_Excel.py` and `Build_Monthly.py` **without** `-VerifyOnly` rebuild their Excel files, so test on a copy. The data-producing scripts overwrite/re-export their target CSVs when values differ. `Build_Publication_Candidate.py` refuses to overwrite an existing release directory and performs no GitHub actions.

## Limitations

- The Python Excel checking script relies on Excel formula calculation, and the Phase F output comparison uses the independent Node engine for reference. Model agreement cannot verify contractual financing terms or investor returns.
- No test proves all possible user-edited inputs or edge cases. The synthetic scenario test suite covers shipped inputs and five defined Phase D stress changes.
- The current case's WACC, tax, perpetual-growth, funding and opening balance assumptions are illustrative. The conditional ₦40.26m theoretical upside enterprise value is **not** equity value or a verified market valuation.
- This audit does not replace the outstanding **human visual review** of the PowerPoint/PDF and workbook dashboards, or the explicit GitHub publication approval.

**Publication decision:** Include the verified Python sources, helper modules and required reference CSVs in the separate GitHub-ready folder. No GitHub push is authorized by this code audit.

## Release confirmation
The verified workflow includes a Windows-only requirements.txt dependency file for pywin32. The final GitHub-ready candidate includes all twelve Project 2 Python files, their reference CSV dependencies, and this audit report. Publisher tested in a separate sandbox; no GitHub push executed.
