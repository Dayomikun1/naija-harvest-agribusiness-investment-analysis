"""Stage the same local release as the PowerShell builder. No upload or git operations."""
import csv
import hashlib
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parent
DESTINATION = ROOT.parent / "05_Portfolio_Publication" / "Project_2_GitHub_Ready"
FILES = (
    "README.md",
    "AGENTS.md",
    "requirements.txt",
    ".gitignore",
    "01_Project_Charter/Project_2_Charter.md",
    "02_Source_Data/Source_Inventory_and_Provenance.md",
    "03_Historical_Financials/Historical_Operating_Statement_2024_2025.csv",
    "03_Historical_Financials/Monthly_Operating_Reconstruction_2024_2025.csv",
    "03_Historical_Financials/README_Historical_Reconstruction.md",
    "03_Historical_Financials/Build_Historical_Operating_Statement.ps1",
    "04_Assumptions/Phase_C_Methodology.md",
    "04_Assumptions/Assumption_Register_Template.csv",
    "04_Assumptions/Phase_C_Register.csv",
    "04_Assumptions/Opening_2026_Hypothetical.csv",
    "04_Assumptions/Test_Phase_C.ps1",
    "05_Three_Statement_Model/Naija_Harvest_Phase_D.xlsx",
    "05_Three_Statement_Model/Phase_D_Readme.md",
    "05_Three_Statement_Model/Integrated_Projection_2026_2030_All_Scenarios.csv",
    "05_Three_Statement_Model/Build_Projection_Engine.ps1",
    "05_Three_Statement_Model/Model_Layout.js",
    "05_Three_Statement_Model/Build_Excel.ps1",
    "06_DCF_and_Valuation/Phase_E_Financing_Feasibility_Memo.md",
    "06_DCF_and_Valuation/Phase_E_Annual_Funding_Profile.csv",
    "06_DCF_and_Valuation/Phase_E_Liquidity_Financing.ps1",
    "06_DCF_and_Valuation/Phase_F/Assumptions.md",
    "06_DCF_and_Valuation/Phase_F/Feasibility.md",
    "06_DCF_and_Valuation/Phase_F/Funding.csv",
    "06_DCF_and_Valuation/Phase_F/Debt_Service.csv",
    "06_DCF_and_Valuation/Phase_F/Phase_F_Monthly.xlsx",
    "06_DCF_and_Valuation/Phase_F/Monthly.js",
    "06_DCF_and_Valuation/Phase_F/Build_Monthly.ps1",
    "06_DCF_and_Valuation/Phase_I_Conditional_DCF_and_Limitations.md",
    "06_DCF_and_Valuation/Naija_Harvest_Phase_I_Conditional_DCF_Verified.xlsx",
    "06_DCF_and_Valuation/Phase_I_FCFF_Bridge_2026_2030.csv",
    "06_DCF_and_Valuation/Phase_I_Conditional_DCF_Grid.csv",
    "06_DCF_and_Valuation/Phase_I_Conditional_DCF.ps1",
    "06_DCF_and_Valuation/Phase_I_Excel_Reconciliation_Report.md",
    "07_Sensitivity_Analysis/Phase_G_Sensitivity_and_Decision_Review.md",
    "07_Sensitivity_Analysis/Phase_G_Screening_48_Paths.csv",
    "07_Sensitivity_Analysis/Phase_G_Investment_Screening.ps1",
    "08_Investment_Memo/Phase_H_Investment_Committee_Memo.md",
    "09_Presentation/Naija_Harvest_Investment_Committee_Presentation.pptx",
    "09_Presentation/Naija_Harvest_Investment_Committee_Presentation.pdf",
    "portfolio_io.py",
    "portfolio_excel.py",
    "Build_Publication_Candidate.py",
    "03_Historical_Financials/Build_Historical_Operating_Statement.py",
    "04_Assumptions/Test_Phase_C.py",
    "05_Three_Statement_Model/Build_Projection_Engine.py",
    "05_Three_Statement_Model/Build_Excel.py",
    "06_DCF_and_Valuation/Phase_E_Liquidity_Financing.py",
    "06_DCF_and_Valuation/Phase_F/Build_Monthly.py",
    "06_DCF_and_Valuation/Phase_I_Conditional_DCF.py",
    "06_DCF_and_Valuation/Audit_Verified_Workbook.py",
    "07_Sensitivity_Analysis/Phase_G_Investment_Screening.py",
    "05_Three_Statement_Model/Excel_Reconciliation.csv",
    "06_DCF_and_Valuation/Phase_F/Monthly.csv",
    "PYTHON_QA_REPORT.md",
)


def main():
    if DESTINATION.exists():
        raise FileExistsError(f"Refusing to overwrite existing release candidate: {DESTINATION}")
    for relative in FILES:
        if not (ROOT / relative).is_file():
            raise FileNotFoundError(relative)
    DESTINATION.mkdir(parents=True, exist_ok=False)
    manifest = []
    for relative in FILES:
        source = ROOT / relative
        target = DESTINATION / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        digest = hashlib.sha256(target.read_bytes()).hexdigest().upper()
        manifest.append((relative, target.stat().st_size, digest))
    with (DESTINATION / "RELEASE_MANIFEST.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle, quoting=csv.QUOTE_ALL)
        writer.writerow(["RelativePath", "Bytes", "SHA256"])
        writer.writerows(manifest)
    print(f"PASS copied {len(manifest)} selected files with SHA-256 hashes to {DESTINATION}")
    original = DESTINATION / "06_DCF_and_Valuation/Naija_Harvest_Phase_I_Conditional_DCF.xlsx"
    print("Contains original incorrect DCF?", original.exists())


if __name__ == "__main__":
    main()
