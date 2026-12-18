"""Shared CSV conventions for the synthetic Naija Harvest case."""
import csv
from decimal import Decimal as D, getcontext
from pathlib import Path

getcontext().prec = 40
ROOT = Path(__file__).resolve().parent
HISTORY, INPUTS, MODEL, DCF, SCREEN, MONTHLY = [
    ROOT / name for name in ["03_Historical_Financials","04_Assumptions","05_Three_Statement_Model","06_DCF_and_Valuation","07_Sensitivity_Analysis","06_DCF_and_Valuation/Phase_F"]
]
CASES = ("Downside", "Base", "Upside")
YEARS = range(2026, 2031)
HIST = "Historical_Operating_Statement_2024_2025.csv"
MONTH = "Monthly_Operating_Reconstruction_2024_2025.csv"
TEMPLATE = "Assumption_Register_Template.csv"
OPEN = "Opening_2026_Hypothetical.csv"
REGISTER = "Phase_C_Register.csv"
RECON = "Excel_Reconciliation.csv"
FORECAST = "Integrated_Projection_2026_2030_All_Scenarios.csv"
PROFILE = "Phase_E_Annual_Funding_Profile.csv"
STRUCTURES = "Phase_E_Equity_Structures_Comparison.csv"
GRID = "Phase_I_Conditional_DCF_Grid.csv"
BRIDGE = "Phase_I_FCFF_Bridge_2026_2030.csv"
SERVICE = "Debt_Service.csv"
FUNDING = "Funding.csv"
LEDGER = "Monthly.csv"
GATES = "Phase_G_Gates_By_Scenario.csv"
PATHS = "Phase_G_Screening_48_Paths.csv"
SHOCKS = "Phase_G_Sensitivity_vs_40m_Equity.csv"
HEADERS = {
    "Historical_Operating_Statement_2024_2025.csv":
        "Year,NetRevenue_NGN,EstimatedCOGS_NGN,EstimatedGrossProfit_NGN,GrossMargin_Pct,FixedOperatingExpenses_NGN,VariableOperatingExpenses_NGN,TotalOperatingExpenses_NGN,EstimatedOperatingProfit_NGN,OperatingMargin_Pct,OtherIncome_NGN,Depreciation_NGN,Interest_NGN,IncomeTax_NGN,NetIncome_NGN,OperatingCashFlow_NGN".split(","),
    "Monthly_Operating_Reconstruction_2024_2025.csv":
        "Month,NetRevenue_NGN,EstimatedCOGS_NGN,EstimatedGrossProfit_NGN,FixedOperatingExpenses_NGN,VariableOperatingExpenses_NGN,TotalOperatingExpenses_NGN,EstimatedOperatingProfit_NGN".split(","),
    "Opening_2026_Hypothetical.csv":
        "Opening_2026_Hypothetical,NGN,Basis".split(","),
    "Excel_Reconciliation.csv":
        "Scenario,Year,Field,Excel,Engine,AbsoluteDifference,Tolerance".split(","),
    "Integrated_Projection_2026_2030_All_Scenarios.csv":
        "Scenario,Year,VolumeIndex,PriceIndex,UnitCostIndex,Revenue_NGN,COGS_NGN,GrossProfit_NGN,FixedExpenses_NGN,VariableExpenses_NGN,Implementation_NGN,Depreciation_NGN,IllustrativeEBIT_NGN,Interest_NGN,Pretax_NGN,Tax_NGN,NetIncome_NGN,AccountsReceivable_NGN,Inventory_NGN,AccountsPayable_NGN,OperatingNWC_NGN,ChangeNWC_NGN,CFO_NGN,Capex_NGN,CFI_NGN,DebtDraw_NGN,Principal_NGN,EquityInjection_NGN,Distribution_NGN,CFF_NGN,OpeningCash_NGN,ClosingCash_NGN,ClosingPPE_NGN,ClosingDebt_NGN,ClosingEquity_NGN,Assets_NGN,LiabilitiesAndEquity_NGN,MinimumCashFloor_NGN,PreFundingCash_NGN,LiquidityShortfall_NGN,BalanceCheck_NGN,CashCheck_NGN,PPECheck_NGN,DebtCheck_NGN,EquityCheck_NGN,CFOCheck_NGN".split(","),
    "Phase_E_Annual_Funding_Profile.csv":
        "Scenario,Year,Revenue_NGN,NetIncome_NGN,CFO_NGN,Capex_NGN,UnfundedClosingCash_NGN,MinimumCashFloor_NGN,UnfundedGap_NGN,HypotheticalNewEquityAtYearEnd_NGN,HypotheticalCumulativeEquity_NGN,ProFormaClosingCashAfterEquity_NGN,FundingTiming,EvidenceStatus".split(","),
    "Phase_E_Equity_Structures_Comparison.csv":
        "Scenario,FirstYearEndBreach,PeakYearEndGapYear,UpfrontEquityToMeetAllYearEnds_NGN,TotalStagedEquityBy2030_NGN,AdditionalEquityNeededIn2026_NGN,MostNegativeUnfundedCash_NGN,UnfundedClosingCash2030_NGN,ViableWithoutFinancing,MajorCaveat".split(","),
    "Phase_I_Conditional_DCF_Grid.csv":
        "Scenario,WACC,TerminalGrowth,PVExplicitFiveYearFCFF_NGN,EBIT2030_NGN,FCFF2030_NGN,TerminalYearNormalizedCapex_NGN,TerminalYearIncrementalNWC_NGN,TerminalYearFCFF_NGN,TerminalEconomicsPass,IllustrativeTerminalValue2030_NGN,PVTerminal_NGN,ConditionalEnterpriseValue_NGN,CasesPassingMonthlyCashFloor,CasesPassingAllYearsDebtService,Investable,Status,Currency".split(","),
    "Phase_I_FCFF_Bridge_2026_2030.csv":
        "Scenario,Year,Period,EBIT_NGN,IllustrativeUnleveredTax_NGN,NOPAT_NGN,Depreciation_NGN,MaintenanceAndExpansionCapex_NGN,ChangeOperatingNWC_NGN,UnleveredFCFF_NGN,PositiveFCFF,Source".split(","),
    "Phase_G_Gates_By_Scenario.csv":
        "Case,Paths,CashPass,CashFail,CreditPass,CreditFail,Decision".split(","),
    "Phase_G_Screening_48_Paths.csv":
        "Case,Test,FirstCashFloorBreach,FirstUnpaid,PeakResidualGap_NGN,NewEquity_NGN,NewBorrowing_NGN,NewInterest_NGN,FinancingFee_NGN,MinimumAnnualDSCR,CashFloorGate,CoverageGate,ScreenResult,Assumptions".split(","),
    "Phase_G_Sensitivity_vs_40m_Equity.csv":
        "Case,Reference,Alternative,ReferencePeakGap_NGN,AlternativePeakGap_NGN,GapChange_NGN,ReferenceFirstBreach,AlternativeFirstBreach,AlternativeCashGate,AlternativeCreditGate".split(","),
}


def check(condition, message):
    if not condition:
        raise ValueError(message)


def close(a, b, label, tolerance="0.01"):
    check(abs(D(str(a)) - D(str(b))) <= D(tolerance), f"{label}: {a} vs {b}")


def read(path, count=None):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.DictReader(stream))
    if count is not None:
        check(len(rows) == count, f"{path.name}: expected {count} rows")
    return rows


def render(path, rows):
    import io
    stream = io.StringIO(newline="")
    writer = csv.writer(stream, quoting=csv.QUOTE_ALL)
    fields = HEADERS[path.name]
    writer.writerow(fields)
    for row in rows:
        check(len(row) == len(fields), f"{path.name}: column count")
        writer.writerow(format(x, "f") if isinstance(x, D) else x for x in row)
    return stream.getvalue().encode("utf-8-sig")


def save(path, rows):
    data = render(path, rows)
    if not path.exists() or path.read_bytes() != data:
        path.write_bytes(data)
    print(f"PASS {path.name}: {len(rows)} rows")


def scenario(rows, case):
    selected = sorted((r for r in rows if r["Scenario"] == case), key=lambda r: r["Year"])
    check([int(r["Year"]) for r in selected] == list(YEARS), f"Years: {case}")
    return selected
